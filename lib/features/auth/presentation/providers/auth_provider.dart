import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/check_session.dart';
import '../../domain/usecases/login_user.dart';
import '../../domain/usecases/logout_user.dart';
import '../../domain/usecases/register_user.dart';
import '../../domain/usecases/resend_otp.dart';
import '../../domain/usecases/verify_otp.dart';

/// Lifecycle of the session, as the UI must understand it.
enum AuthStatus {
  /// No decision made yet — restore a stored session first.
  initial,

  /// Restoring or submitting a request.
  loading,

  /// Signed in and ready.
  authenticated,

  /// Signed out.
  unauthenticated,

  /// Registered but awaiting phone OTP.
  otpRequired,

  /// An operation failed; see [errorMessage].
  error,
}

/// ViewModel for authentication — the ViewModel half of MVVM.
///
/// Owns no widgets and no HTTP: it invokes use cases and publishes state.
/// Registered as a **factory** in `auth_di.dart` so it is disposed when the
/// auth flow is left (SRS `SI-04`).
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required this.loginUser,
    required this.registerUser,
    required this.verifyOtp,
    required this.resendOtp,
    required this.logoutUser,
    required this.checkSession,
    Duration otpTtl = const Duration(seconds: 300),
    Duration resendCooldown = const Duration(seconds: 45),
  }) : otpTtlSeconds = otpTtl.inSeconds,
       otpResendCooldownSeconds = resendCooldown.inSeconds;

  final LoginUser loginUser;
  final RegisterUser registerUser;
  final VerifyOtp verifyOtp;
  final ResendOtp resendOtp;
  final LogoutUser logoutUser;
  final CheckSession checkSession;

  /// Time-to-live of an OTP (SRS `FR-AUTH-03`).
  final int otpTtlSeconds;

  /// Client throttle between resend requests; the backend also rate-limits.
  final int otpResendCooldownSeconds;

  AuthStatus _status = AuthStatus.initial;
  AuthStatus get status => _status;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _pendingPhone;
  String? get pendingPhone => _pendingPhone;

  UserEntity? _user;
  UserEntity? get user => _user;

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  bool _isResendingOtp = false;
  bool get isResendingOtp => _isResendingOtp;

  int _otpSecondsRemaining = 0;
  int get otpSecondsRemaining => _otpSecondsRemaining;

  int _otpResendCooldownRemaining = 0;
  int get otpResendCooldownRemaining => _otpResendCooldownRemaining;

  String? _otpNotice;
  String? get otpNotice => _otpNotice;

  Timer? _otpTimer;

  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isLoading =>
      _status == AuthStatus.loading || _status == AuthStatus.initial;
  bool get canResendOtp =>
      !_isResendingOtp &&
      !_isSubmitting &&
      _otpResendCooldownRemaining == 0 &&
      pendingOtpPhone != null;

  String? get pendingOtpPhone => _pendingPhone ?? _user?.phone;

  /// Clears a surfaced error so the UI stops showing it.
  void clearError() {
    if (_errorMessage == null && _status != AuthStatus.error) return;
    _errorMessage = null;
    if (_status == AuthStatus.error && pendingOtpPhone != null) {
      _status = AuthStatus.otpRequired;
    } else {
      _status = _user != null
          ? AuthStatus.authenticated
          : AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  void clearOtpNotice() {
    if (_otpNotice == null) return;
    _otpNotice = null;
    notifyListeners();
  }

  /// Restores a previously stored session on app start.
  Future<bool> restoreSession() async {
    _status = AuthStatus.loading;
    notifyListeners();

    final result = await checkSession(const NoParams());
    final hasSession = result.fold((_) => false, (ok) => ok);

    _status = hasSession
        ? AuthStatus.authenticated
        : AuthStatus.unauthenticated;
    notifyListeners();
    return hasSession;
  }

  Future<void> signIn({required String email, required String password}) =>
      _submit(
        loginUser(LoginParams(email: email, password: password)),
        onSuccess: (user) {
          _user = user;
          if (user.isVerified) {
            _pendingPhone = null;
            _stopOtpTimer();
            _otpNotice = null;
            return AuthStatus.authenticated;
          }
          _pendingPhone = user.phone;
          _startOtpWindow();
          _otpNotice = 'Enter the code we sent to ${user.phone}.';
          return AuthStatus.otpRequired;
        },
      );

  Future<void> signUp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) => _submit(
    registerUser(
      RegisterParams(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
      ),
    ),
    onSuccess: (user) {
      _user = user;
      _pendingPhone = phone;
      _startOtpWindow();
      _otpNotice = 'We sent a 6-digit code to $phone.';
      return AuthStatus.otpRequired;
    },
  );

  Future<void> confirmOtp({required String code}) {
    final phone = pendingOtpPhone;
    if (phone == null) {
      _errorMessage = 'We couldn’t find a pending verification.';
      _status = AuthStatus.error;
      notifyListeners();
      return Future.value();
    }

    return _submit(
      verifyOtp(VerifyOtpParams(phone: phone, code: code)),
      onSuccess: (user) {
        _user = user;
        _pendingPhone = null;
        _stopOtpTimer();
        _otpNotice = null;
        return AuthStatus.authenticated;
      },
    );
  }

  Future<void> requestOtpResend() async {
    final phone = pendingOtpPhone;
    if (phone == null) {
      _errorMessage = 'No phone number found for verification.';
      _status = AuthStatus.error;
      notifyListeners();
      return;
    }
    if (!canResendOtp) return;

    _isResendingOtp = true;
    _errorMessage = null;
    _otpNotice = null;
    // Keep the screen on the OTP step while a fresh code is requested.
    _status = AuthStatus.otpRequired;
    notifyListeners();

    final result = await resendOtp(ResendOtpParams(phone: phone));

    result.fold(
      (failure) {
        _errorMessage = failure.message;
        _status = AuthStatus.error;
      },
      (_) {
        _startOtpWindow();
        _otpNotice = 'A new code was sent to $phone.';
        _status = AuthStatus.otpRequired;
      },
    );

    _isResendingOtp = false;
    notifyListeners();
  }

  Future<void> signOut() async {
    final result = await logoutUser(const NoParams());
    result.fold((_) {}, (_) {});
    _user = null;
    _pendingPhone = null;
    _errorMessage = null;
    _otpNotice = null;
    _stopOtpTimer();
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  void beginOtpVerification({String? phone}) {
    _pendingPhone = phone ?? _pendingPhone;
    _errorMessage = null;
    _otpNotice = null;
    _status = AuthStatus.otpRequired;
    if (_otpSecondsRemaining == 0) {
      _otpSecondsRemaining = otpTtlSeconds;
      _otpResendCooldownRemaining = otpResendCooldownSeconds;
      _startOtpTicker();
    }
    notifyListeners();
  }

  // ── Internals ────────────────────────────────────────────────────────

  Future<void> _submit(
    Future<Either<Failure, UserEntity>> action, {
    required AuthStatus Function(UserEntity user) onSuccess,
  }) async {
    _isSubmitting = true;
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    final result = await action;

    result.fold(
      (failure) {
        _errorMessage = failure.message;
        _status = AuthStatus.error;
      },
      (user) {
        _status = onSuccess(user);
      },
    );
    _isSubmitting = false;
    notifyListeners();
  }

  void _startOtpWindow() {
    _otpSecondsRemaining = otpTtlSeconds;
    _otpResendCooldownRemaining = otpResendCooldownSeconds;
    _startOtpTicker();
  }

  void _startOtpTicker() {
    _otpTimer?.cancel();
    _otpTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      var changed = false;
      if (_otpSecondsRemaining > 0) {
        _otpSecondsRemaining -= 1;
        changed = true;
      }
      if (_otpResendCooldownRemaining > 0) {
        _otpResendCooldownRemaining -= 1;
        changed = true;
      }
      if (!changed) {
        _otpTimer?.cancel();
        return;
      }
      notifyListeners();
      if (_otpSecondsRemaining == 0 && _otpResendCooldownRemaining == 0) {
        _otpTimer?.cancel();
      }
    });
  }

  void _stopOtpTimer() {
    _otpTimer?.cancel();
    _otpTimer = null;
    _otpSecondsRemaining = 0;
    _otpResendCooldownRemaining = 0;
  }

  @override
  void dispose() {
    _otpTimer?.cancel();
    super.dispose();
  }
}
