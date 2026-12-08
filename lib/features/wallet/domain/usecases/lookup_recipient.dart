import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/wallet_entity.dart';
import '../repositories/wallet_repository.dart';

/// Resolves the recipient preview shown before a transfer is committed.
///
/// Rejects empty and self-referencing queries client-side so an obvious
/// mistake never costs a round trip (SRS `FR-TRF-02`, `FR-TRF-07`).
class LookupRecipient extends UseCase<WalletEntity, String> {
  const LookupRecipient(this.repository);

  final WalletRepository repository;

  @override
  Future<Either<Failure, WalletEntity>> call(String params) {
    final query = params.trim();
    if (query.isEmpty) {
      return Future.value(
        const Left(Failure.validation('Enter a phone number or wallet ID.')),
      );
    }
    return repository.lookupRecipient(query);
  }
}
