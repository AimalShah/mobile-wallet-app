import 'package:dartz/dartz.dart';

import '../error/failure.dart';

/// A single, well-defined business action.
///
/// Use cases sit at the centre of the architecture: they orchestrate domain
/// rules and repository calls, and they are the only thing the presentation
/// layer invokes to change state. They must stay free of Flutter, HTTP and
/// storage imports (SRS `NFR-MAINT-02`).
///
/// ```dart
/// class LoginUser extends UseCase<UserEntity, LoginParams> {
///   LoginUser(this.repository);
///   final AuthRepository repository;
///
///   @override
///   Future<Either<Failure, UserEntity>> call(LoginParams params) async {
///     if (!params.email.contains('@')) {
///       return const Failure.validation('Enter a valid email address.');
///     }
///     return repository.login(email: params.email, password: params.password);
///   }
/// }
/// ```
abstract class UseCase<T, Params> {
  const UseCase();

  Future<Either<Failure, T>> call(Params params);
}

/// For use cases that take no input (e.g. `FetchWallet`).
class NoParams {
  const NoParams();
}
