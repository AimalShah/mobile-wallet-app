import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/wallet_entity.dart';
import '../repositories/wallet_repository.dart';

/// Loads the signed-in user's wallet.
class GetWallet extends UseCase<WalletEntity, NoParams> {
  const GetWallet(this.repository);

  final WalletRepository repository;

  @override
  Future<Either<Failure, WalletEntity>> call(NoParams params) =>
      repository.getWallet();
}
