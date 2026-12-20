import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:mobile_wallet_app/core/error/failure.dart';
import 'package:mobile_wallet_app/core/config/responsive_config.dart';
import 'package:mobile_wallet_app/core/theme/app_theme.dart';
import 'package:mobile_wallet_app/features/auth/domain/entities/user_entity.dart';
import 'package:mobile_wallet_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile_wallet_app/features/auth/domain/usecases/check_session.dart';
import 'package:mobile_wallet_app/features/auth/domain/usecases/login_user.dart';
import 'package:mobile_wallet_app/features/auth/domain/usecases/logout_user.dart';
import 'package:mobile_wallet_app/features/auth/domain/usecases/register_user.dart';
import 'package:mobile_wallet_app/features/auth/domain/usecases/resend_otp.dart';
import 'package:mobile_wallet_app/features/auth/domain/usecases/verify_otp.dart';
import 'package:mobile_wallet_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:mobile_wallet_app/features/auth/presentation/screens/register_screen.dart';
import 'package:mobile_wallet_app/features/auth/presentation/screens/verify_otp_screen.dart';

class _Repo implements AuthRepository {
  static const user = UserEntity(
    id: 'u1',
    fullName: 'Ali Khan',
    email: 'ali@example.com',
    phone: '03001234567',
  );

  @override
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  }) async => const Right(user);

  @override
  Future<Either<Failure, UserEntity>> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async => const Right(user);

  @override
  Future<Either<Failure, UserEntity>> verifyOtp({
    required String phone,
    required String code,
  }) async => const Right(user);

  @override
  Future<Either<Failure, Unit>> resendOtp({required String phone}) async =>
      const Right(unit);

  @override
  Future<Either<Failure, Unit>> logout() async => const Right(unit);

  @override
  Future<bool> hasSession() async => false;
}

AuthProvider _provider() {
  final repo = _Repo();
  return AuthProvider(
    loginUser: LoginUser(repo),
    registerUser: RegisterUser(repo),
    verifyOtp: VerifyOtp(repo),
    resendOtp: ResendOtp(repo),
    logoutUser: LogoutUser(repo),
    checkSession: CheckSession(repo),
  );
}

Widget _wrap(Widget child, AuthProvider provider) =>
    ChangeNotifierProvider.value(
      value: provider,
      child: MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) {
          ResponsiveConfig.init(context);
          return child ?? const SizedBox.shrink();
        },
        home: child,
      ),
    );

void main() {
  testWidgets('register screen shows simulated disclosure and validates form', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 3600);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() => tester.view.resetPhysicalSize());
    addTearDown(() => tester.view.resetDevicePixelRatio());
    final provider = _provider();
    await tester.pumpWidget(_wrap(const RegisterScreen(), provider));

    expect(find.textContaining('Simulated environment'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(4));

    await tester.tap(find.byKey(const Key('register_submit')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      find.textContaining('Please confirm before creating your account'),
      findsOneWidget,
    );
    provider.dispose();
  });

  testWidgets('OTP screen shows 6 inputs, resend cooldown and expiry', (
    tester,
  ) async {
    final provider = _provider();
    await provider.signUp(
      fullName: 'Ali Khan',
      email: 'ali@example.com',
      phone: '03001234567',
      password: 'strongpass1',
    );
    await tester.pumpWidget(_wrap(const VerifyOtpScreen(), provider));

    expect(find.byType(TextField), findsNWidgets(6));
    expect(find.textContaining('Code expires in'), findsOneWidget);
    expect(find.textContaining('Resend code in'), findsOneWidget);
    expect(find.textContaining('No real SMS is sent'), findsOneWidget);
    provider.dispose();
  });
}
