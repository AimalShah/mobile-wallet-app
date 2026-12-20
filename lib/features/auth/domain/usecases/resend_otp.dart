import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

class ResendOtpParams extends Equatable {
  const ResendOtpParams({required this.phone});

  final String phone;

  @override
  List<Object?> get props => [phone];
}

/// Requests a new OTP for a phone number that is still pending verification.
///
/// The backend enforces cooldown/rate limits; the client also throttles resend
/// to avoid spamming the user and the server (SRS `FR-AUTH-03`, `NFR-SEC-06`).
class ResendOtp extends UseCase<Unit, ResendOtpParams> {
  const ResendOtp(this.repository);

  final AuthRepository repository;

  @override
  Future<Either<Failure, Unit>> call(ResendOtpParams params) async {
    final phone = params.phone.replaceAll(RegExp(r'[\s-]'), '');
    if (phone.isEmpty) {
      return const Left(
        Failure.validation('No phone number found for verification.'),
      );
    }
    return repository.resendOtp(phone: phone);
  }
}
