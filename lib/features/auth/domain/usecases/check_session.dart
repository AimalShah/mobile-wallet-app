import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

/// Reports whether a usable session already exists on disk.
///
/// Kept as its own use case so the provider never reaches through another
/// use case to get at the repository.
class CheckSession extends UseCase<bool, NoParams> {
  const CheckSession(this.repository);

  final AuthRepository repository;

  @override
  Future<Either<Failure, bool>> call(NoParams params) async {
    try {
      return Right(await repository.hasSession());
    } catch (_) {
      // A storage failure means "not signed in" for restoration purposes.
      return const Right(false);
    }
  }
}
