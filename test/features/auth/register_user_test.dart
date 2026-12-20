import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile_wallet_app/core/error/failure.dart';
import 'package:mobile_wallet_app/features/auth/domain/entities/user_entity.dart';
import 'package:mobile_wallet_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile_wallet_app/features/auth/domain/usecases/register_user.dart';
import 'package:mobile_wallet_app/features/auth/domain/usecases/resend_otp.dart';
import 'package:mobile_wallet_app/features/auth/domain/usecases/verify_otp.dart';

class _FakeAuthRepository implements AuthRepository {
  RegisterParams? lastRegistration;
  String? lastOtp;
  String? lastResendPhone;
  int registerCalls = 0;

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
  }) async {
    registerCalls++;
    lastRegistration = RegisterParams(
      fullName: fullName,
      email: email,
      phone: phone,
      password: password,
    );
    return const Right(user);
  }

  @override
  Future<Either<Failure, UserEntity>> verifyOtp({
    required String phone,
    required String code,
  }) async {
    lastOtp = code;
    return const Right(user);
  }

  @override
  Future<Either<Failure, Unit>> resendOtp({required String phone}) async {
    lastResendPhone = phone;
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> logout() async => const Right(unit);

  @override
  Future<bool> hasSession() async => false;
}

void main() {
  late _FakeAuthRepository repo;
  late RegisterUser usecase;

  RegisterParams valid({
    String name = 'Ali Khan',
    String email = 'ali@example.com',
    String phone = '0300 1234567',
    String password = 'strongpass1',
  }) => RegisterParams(
    fullName: name,
    email: email,
    phone: phone,
    password: password,
  );

  setUp(() {
    repo = _FakeAuthRepository();
    usecase = RegisterUser(repo);
  });

  group('RegisterUser', () {
    test('normalizes phone and forwards validated input', () async {
      final result = await usecase(valid());

      expect(result.isRight(), isTrue);
      expect(repo.registerCalls, 1);
      expect(repo.lastRegistration?.phone, '03001234567');
      expect(repo.lastRegistration?.email, 'ali@example.com');
    });

    test('accepts international phone format', () async {
      final result = await usecase(valid(phone: '+92 300-1234567'));
      expect(result.isRight(), isTrue);
      expect(repo.lastRegistration?.phone, '+923001234567');
    });

    test('rejects invalid name, email, phone and weak password', () async {
      expect(
        (await usecase(valid(name: 'A'))).fold((f) => f.code, (_) => null),
        'VALIDATION_ERROR',
      );
      expect(
        (await usecase(valid(email: 'bad'))).fold((f) => f.code, (_) => null),
        'VALIDATION_ERROR',
      );
      expect(
        (await usecase(valid(phone: '12345'))).fold((f) => f.code, (_) => null),
        'VALIDATION_ERROR',
      );
      expect(
        (await usecase(valid(password: 'short')))
            .fold((f) => f.code, (_) => null),
        'VALIDATION_ERROR',
      );
      expect(
        (await usecase(valid(password: 'lettersonly')))
            .fold((f) => f.code, (_) => null),
        'VALIDATION_ERROR',
      );
      expect(repo.registerCalls, 0);
    });
  });

  group('VerifyOtp', () {
    test('rejects malformed code without calling the repository', () async {
      final verify = VerifyOtp(repo);
      final result = await verify(
        const VerifyOtpParams(phone: '03001234567', code: '12 3'),
      );
      expect(result.isLeft(), isTrue);
      expect(repo.lastOtp, isNull);
    });

    test('normalizes whitespace and verifies a 6-digit code', () async {
      final verify = VerifyOtp(repo);
      final result = await verify(
        const VerifyOtpParams(phone: '03001234567', code: '4 8 2 9 1 0'),
      );
      expect(result.isRight(), isTrue);
      expect(repo.lastOtp, '482910');
    });
  });

  group('ResendOtp', () {
    test('normalizes phone before requesting a new code', () async {
      final resend = ResendOtp(repo);
      final result = await resend(
        const ResendOtpParams(phone: '0300 123-4567'),
      );
      expect(result.isRight(), isTrue);
      expect(repo.lastResendPhone, '03001234567');
    });

    test('rejects a missing phone', () async {
      final resend = ResendOtp(repo);
      final result = await resend(const ResendOtpParams(phone: '   '));
      expect(result.isLeft(), isTrue);
      expect(repo.lastResendPhone, isNull);
    });
  });
}
