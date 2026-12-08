import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class VerifyOtpParams extends Equatable {
  const VerifyOtpParams({required this.phone, required this.code});

  final String phone;
  final String code;

  @override
  List<Object?> get props => [phone, code];
}

/// Confirms the phone number; success activates the wallet (SRS `FR-AUTH-03`).
class VerifyOtp extends UseCase<UserEntity, VerifyOtpParams> {
  const VerifyOtp(this.repository);

  final AuthRepository repository;

  @override
  Future<Either<Failure, UserEntity>> call(VerifyOtpParams params) {
    final code = params.code.replaceAll(RegExp(r'\s'), '');

    if (code.length != 6 || int.tryParse(code) == null) {
      return Future.value(
        const Left(Failure.validation('Enter the 6-digit code we sent you.')),
      );
    }

    return repository.verifyOtp(phone: params.phone, code: code);
  }
}
