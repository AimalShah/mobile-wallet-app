import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/check_session.dart';
import '../../domain/usecases/login_user.dart';
import '../../domain/usecases/logout_user.dart';
import '../../domain/usecases/register_user.dart';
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
    required this.logoutUser,
    required this.checkSession,
  });

  final LoginUser loginUser;
  final RegisterUser registerUser;
  final VerifyOtp verifyOtp;
  final LogoutUser logoutUser;
  final CheckSession checkSession;

  AuthStatus _status = AuthStatus.initial;
  AuthStatus get status => _status;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _pendingPhone;
  String? get pendingPhone => _pendingPhone;

  UserEntity? _user;
  UserEntity? get user => _user;

  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isLoading =>
      _status == AuthStatus.loading || _status == AuthStatus.initial;

  /// Clears a surfaced error so the UI stops showing it.
  void clearError() {
    if (_errorMessage == null && _status != AuthStatus.error) return;
    _errorMessage = null;
    _status =
        _user != null ? AuthStatus.authenticated : AuthStatus.unauthenticated;
    notifyListeners();
  }

  /// Restores a previously stored session on app start.
  Future<bool> restoreSession() async {
    _status = AuthStatus.loading;
    notifyListeners();

    final result = await checkSession(const NoParams());
    final hasSession = result.fold((_) => false, (ok) => ok);

    _status = hasSession ? AuthStatus.authenticated : AuthStatus.unauthenticated;
    notifyListeners();
    return hasSession;
  }

  Future<void> signIn({required String email, required String password}) =>
      _submit(
        loginUser(LoginParams(email: email, password: password)),
        onSuccess: (user) {
          _user = user;
          _pendingPhone = null;
          return user.isVerified
              ? AuthStatus.authenticated
              : AuthStatus.otpRequired;
        },
      );

  Future<void> signUp({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) =>
      _submit(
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
          return AuthStatus.otpRequired;
        },
      );

  Future<void> confirmOtp({required String code}) {
    final phone = _pendingPhone ?? _user?.phone;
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
        return AuthStatus.authenticated;
      },
    );
  }

  Future<void> signOut() async {
    final result = await logoutUser(const NoParams());
    result.fold((_) {}, (_) {});
    _user = null;
    _pendingPhone = null;
    _errorMessage = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  // ── Internals ────────────────────────────────────────────────────────

  Future<void> _submit(
    Future<Either<Failure, UserEntity>> action, {
    required AuthStatus Function(UserEntity user) onSuccess,
  }) async {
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
    notifyListeners();
  }
}
