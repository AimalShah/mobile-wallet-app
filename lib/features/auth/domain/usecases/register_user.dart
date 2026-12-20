import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';
import 'login_user.dart';

class RegisterParams extends Equatable {
  const RegisterParams({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.password,
  });

  final String fullName;
  final String email;
  final String phone;
  final String password;

  @override
  List<Object?> get props => [fullName, email, phone, password];
}

/// Creates an account and starts OTP verification.
///
/// Enforces the client-side shape of the password policy; the server remains
/// the authority (SRS `FR-AUTH-11`).
class RegisterUser extends UseCase<UserEntity, RegisterParams> {
  const RegisterUser(this.repository);

  final AuthRepository repository;

  static const int minPasswordLength = 8;

  @override
  Future<Either<Failure, UserEntity>> call(RegisterParams params) async {
    final fullName = params.fullName.trim();
    final email = params.email.trim();
    final phone = params.phone.replaceAll(RegExp(r'[\s-]'), '');
    final password = params.password;

    if (fullName.length < 2) {
      return const Left(Failure.validation('Enter your full name.'));
    }
    if (!LoginUser.isEmail(email)) {
      return const Left(Failure.validation('Enter a valid email address.'));
    }
    if (!_isPhone(phone)) {
      return const Left(
        Failure.validation(
          'Enter a valid Pakistani mobile number (e.g. 03001234567).',
        ),
      );
    }
    if (password.length < minPasswordLength) {
      return Left(
        Failure.validation(
          'Password must be at least $minPasswordLength characters.',
        ),
      );
    }
    if (!_hasRequiredPasswordMix(password)) {
      return const Left(
        Failure.validation(
          'Use at least one letter and one number in your password.',
        ),
      );
    }

    return repository.register(
      fullName: fullName,
      email: email,
      phone: phone,
      password: password,
    );
  }

  /// Accepts `03XXXXXXXXX` and `+923XXXXXXXXX`.
  static bool _isPhone(String value) =>
      RegExp(r'^(?:\+92|0)3\d{9}$').hasMatch(value);

  /// Client-side hint of the server password policy (SRS `FR-AUTH-11`).
  /// The backend remains authoritative.
  static bool _hasRequiredPasswordMix(String value) =>
      value.contains(RegExp(r'[A-Za-z]')) && value.contains(RegExp(r'\d'));
}
