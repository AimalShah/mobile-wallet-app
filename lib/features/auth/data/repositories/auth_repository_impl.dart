import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

/// Implements the domain contract by talking to the Go backend.
///
/// Every exception thrown by the data source is caught here and converted to
/// a typed [Failure]; nothing above this layer ever handles an exception
/// (SRS `SI-07`).
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required this.remoteDataSource});

  final AuthRemoteDataSource remoteDataSource;

  @override
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  }) => _guard(() => remoteDataSource.login(email: email, password: password));

  @override
  Future<Either<Failure, UserEntity>> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) => _guard(
    () => remoteDataSource.register(
      fullName: fullName,
      email: email,
      phone: phone,
      password: password,
    ),
  );

  @override
  Future<Either<Failure, UserEntity>> verifyOtp({
    required String phone,
    required String code,
  }) => _guard(() => remoteDataSource.verifyOtp(phone: phone, code: code));

  @override
  Future<Either<Failure, Unit>> resendOtp({required String phone}) async {
    try {
      await remoteDataSource.resendOtp(phone: phone);
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(Failure.fromCode(e.code, message: e.message));
    } on NetworkException catch (e) {
      return Left(Failure.network(e.message));
    } on StorageException catch (e) {
      return Left(Failure.validation(e.message));
    } catch (_) {
      return const Left(Failure.unknown());
    }
  }

  @override
  Future<Either<Failure, Unit>> logout() async {
    try {
      await remoteDataSource.logout();
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(Failure.fromCode(e.code, message: e.message));
    } on NetworkException catch (e) {
      return Left(Failure.network(e.message));
    } on StorageException catch (e) {
      return Left(Failure.validation(e.message));
    } catch (_) {
      return const Left(Failure.unknown());
    }
  }

  @override
  Future<bool> hasSession() => remoteDataSource.hasSession();

  /// Runs [action], folding any thrown exception into a [Failure].
  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on ServerException catch (e) {
      return Left(Failure.fromCode(e.code, message: e.message));
    } on NetworkException catch (e) {
      return Left(Failure.network(e.message));
    } on StorageException catch (e) {
      return Left(Failure.validation(e.message));
    } on CacheException catch (e) {
      return Left(Failure.unknown(e.message));
    } catch (_) {
      // Deliberately opaque: an unexpected client-side crash must not leak
      // internals to the user.
      return const Left(Failure.unknown());
    }
  }
}
