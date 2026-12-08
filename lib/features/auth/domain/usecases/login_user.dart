import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginParams extends Equatable {
  const LoginParams({required this.email, required this.password});

  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

/// Signs a user in.
///
/// Validation lives here — before the repository is touched — so an obviously
/// malformed email never costs a network round trip.
class LoginUser extends UseCase<UserEntity, LoginParams> {
  const LoginUser(this.repository);

  final AuthRepository repository;

  @override
  Future<Either<Failure, UserEntity>> call(LoginParams params) async {
    final email = params.email.trim();
    final password = params.password;

    if (email.isEmpty || password.isEmpty) {
      return const Left(Failure.validation('Enter your email and password.'));
    }
    if (!isEmail(email)) {
      return const Left(Failure.validation('Enter a valid email address.'));
    }

    return repository.login(email: email, password: password);
  }

  /// Shared with [RegisterUser] so both use cases agree on what an email is.
  static bool isEmail(String value) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
}
