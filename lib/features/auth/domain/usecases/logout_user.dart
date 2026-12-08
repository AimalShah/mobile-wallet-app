import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

/// Signs the user out, invalidating the session server-side and wiping local
/// token material (SRS `FR-AUTH-04`).
class LogoutUser extends UseCase<Unit, NoParams> {
  const LogoutUser(this.repository);

  final AuthRepository repository;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) =>
      repository.logout();
}
