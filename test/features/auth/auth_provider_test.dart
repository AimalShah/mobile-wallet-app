import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile_wallet_app/core/error/failure.dart';
import 'package:mobile_wallet_app/features/auth/domain/entities/user_entity.dart';
import 'package:mobile_wallet_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile_wallet_app/features/auth/domain/usecases/check_session.dart';
import 'package:mobile_wallet_app/features/auth/domain/usecases/login_user.dart';
import 'package:mobile_wallet_app/features/auth/domain/usecases/logout_user.dart';
import 'package:mobile_wallet_app/features/auth/domain/usecases/register_user.dart';
import 'package:mobile_wallet_app/features/auth/domain/usecases/resend_otp.dart';
import 'package:mobile_wallet_app/features/auth/domain/usecases/verify_otp.dart';
import 'package:mobile_wallet_app/features/auth/presentation/providers/auth_provider.dart';

class _Repo implements AuthRepository {
  bool verified = false;
  bool failResend = false;
  int resendCalls = 0;

  UserEntity get user => UserEntity(
    id: 'u1',
    fullName: 'Ali Khan',
    email: 'ali@example.com',
    phone: '03001234567',
    isVerified: verified,
  );

  @override
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  }) async => Right(user);

  @override
  Future<Either<Failure, UserEntity>> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async => Right(user);

  @override
  Future<Either<Failure, UserEntity>> verifyOtp({
    required String phone,
    required String code,
  }) async {
    verified = true;
    return Right(user);
  }

  @override
  Future<Either<Failure, Unit>> resendOtp({required String phone}) async {
    resendCalls++;
    if (failResend) {
      return Left(Failure.fromCode('RATE_LIMITED'));
    }
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> logout() async => const Right(unit);

  @override
  Future<bool> hasSession() async => false;
}

void main() {
  late _Repo repo;
  late AuthProvider provider;

  setUp(() {
    repo = _Repo();
    provider = AuthProvider(
      loginUser: LoginUser(repo),
      registerUser: RegisterUser(repo),
      verifyOtp: VerifyOtp(repo),
      resendOtp: ResendOtp(repo),
      logoutUser: LogoutUser(repo),
      checkSession: CheckSession(repo),
      resendCooldown: Duration.zero,
    );
  });

  tearDown(() => provider.dispose());

  test('signUp moves to OTP and starts the cooldown/timer', () async {
    await provider.signUp(
      fullName: 'Ali Khan',
      email: 'ali@example.com',
      phone: '03001234567',
      password: 'strongpass1',
    );

    expect(provider.status, AuthStatus.otpRequired);
    expect(provider.pendingPhone, '03001234567');
    expect(provider.otpSecondsRemaining, 300);
    expect(provider.otpResendCooldownRemaining, 0);
    expect(provider.canResendOtp, isTrue);
    expect(provider.otpNotice, isNotNull);
  });

  test('confirmOtp authenticates and clears the OTP window', () async {
    await provider.signUp(
      fullName: 'Ali Khan',
      email: 'ali@example.com',
      phone: '03001234567',
      password: 'strongpass1',
    );
    await provider.confirmOtp(code: '482910');

    expect(provider.status, AuthStatus.authenticated);
    expect(provider.pendingPhone, isNull);
    expect(provider.otpSecondsRemaining, 0);
    expect(provider.user?.isVerified, isTrue);
  });

  test('resend is throttled and surfaces typed failures', () async {
    provider.dispose();
    provider = AuthProvider(
      loginUser: LoginUser(repo),
      registerUser: RegisterUser(repo),
      verifyOtp: VerifyOtp(repo),
      resendOtp: ResendOtp(repo),
      logoutUser: LogoutUser(repo),
      checkSession: CheckSession(repo),
    );
    await provider.signUp(
      fullName: 'Ali Khan',
      email: 'ali@example.com',
      phone: '03001234567',
      password: 'strongpass1',
    );
    await provider.requestOtpResend();
    expect(repo.resendCalls, 0, reason: 'blocked during cooldown');

    // Restart with no cooldown to exercise the failure path.
    provider.dispose();
    provider = AuthProvider(
      loginUser: LoginUser(repo),
      registerUser: RegisterUser(repo),
      verifyOtp: VerifyOtp(repo),
      resendOtp: ResendOtp(repo),
      logoutUser: LogoutUser(repo),
      checkSession: CheckSession(repo),
      resendCooldown: Duration.zero,
    );
    await provider.signUp(
      fullName: 'Ali Khan',
      email: 'ali@example.com',
      phone: '03001234567',
      password: 'strongpass1',
    );

    repo.failResend = true;
    await provider.requestOtpResend();
    expect(repo.resendCalls, 1);
    expect(provider.status, AuthStatus.error);
    expect(provider.errorMessage, isNotNull);

    provider.clearError();
    expect(provider.status, AuthStatus.otpRequired);
  });
}
