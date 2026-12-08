import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure.dart';
import '../../domain/entities/wallet_entity.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../datasources/wallet_remote_datasource.dart';

/// Implements the wallet contract by talking to the Go backend.
class WalletRepositoryImpl implements WalletRepository {
  WalletRepositoryImpl({required this.remoteDataSource});

  final WalletRemoteDataSource remoteDataSource;

  @override
  Future<Either<Failure, WalletEntity>> getWallet() =>
      _guard(() => remoteDataSource.getWallet());

  @override
  Future<Either<Failure, WalletEntity>> lookupRecipient(String query) =>
      _guard(() => remoteDataSource.lookupRecipient(query));

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on ServerException catch (e) {
      return Left(Failure.fromCode(e.code, message: e.message));
    } on NetworkException catch (e) {
      return Left(Failure.network(e.message));
    } on CacheException catch (e) {
      return Left(Failure.unknown(e.message));
    } on StorageException catch (e) {
      return Left(Failure.validation(e.message));
    } catch (_) {
      return const Left(Failure.unknown());
    }
  }
}
