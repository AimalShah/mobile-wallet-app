import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../entities/user_entity.dart';

/// Contract for authentication.
///
/// The domain owns this interface; the data layer implements it. Nothing in
/// `domain/` may import from `data/` (SRS `SI-01`).
abstract class AuthRepository {
  /// Email + password sign-in. Persists the returned token pair on success.
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  });

  /// Creates an account. The wallet is created server-side on OTP success.
  Future<Either<Failure, UserEntity>> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  });

  /// Confirms the phone number and activates the wallet.
  Future<Either<Failure, UserEntity>> verifyOtp({
    required String phone,
    required String code,
  });

  /// Requests a fresh OTP for a pending verification.
  Future<Either<Failure, Unit>> resendOtp({required String phone});

  /// Signs out server-side and clears local session material.
  Future<Either<Failure, Unit>> logout();

  /// True when a usable session already exists on disk.
  Future<bool> hasSession();
}
