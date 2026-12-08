import 'package:equatable/equatable.dart';

/// Categories of failure that can reach the presentation layer.
enum FailureType {
  network,
  server,
  validation,
  auth,
  permission,
  notFound,
  conflict,
  insufficientFunds,
  rateLimited,
  unavailable,
  unknown,
}

/// Typed, user-presentable failure.
///
/// Use cases return `Either<Failure, T>`; repositories are responsible for
/// converting transport and data-source exceptions into a [Failure]. The
/// [code] is the stable machine identifier from SRS Appendix A and must match
/// the backend's error code so the client can branch on it.
class Failure extends Equatable {
  const Failure({
    required this.type,
    required this.code,
    required this.message,
    this.isRetryable = false,
  });

  final FailureType type;

  /// Stable machine-readable code, e.g. `INSUFFICIENT_FUNDS`.
  final String code;

  /// Human-readable message safe to surface directly to the user.
  final String message;

  /// Whether the operation may be retried as-is (safe for idempotent calls).
  final bool isRetryable;

  // ── Constructors for the common cases ────────────────────────────────

  const Failure.validation(this.message)
      : type = FailureType.validation,
        code = 'VALIDATION_ERROR',
        isRetryable = false;

  const Failure.network([this.message = 'No internet connection.'])
      : type = FailureType.network,
        code = 'NETWORK_ERROR',
        isRetryable = true;

  const Failure.server([this.message = 'Something went wrong on our side.'])
      : type = FailureType.server,
        code = 'INTERNAL_ERROR',
        isRetryable = true;

  const Failure.unknown([this.message = 'Something went wrong.'])
      : type = FailureType.unknown,
        code = 'INTERNAL_ERROR',
        isRetryable = false;

  factory Failure.fromCode(String code, {String? message}) => switch (code) {
        'INVALID_CREDENTIALS' => Failure(
            type: FailureType.auth,
            code: code,
            message: message ?? 'Check your email and password.',
          ),
        'TOKEN_EXPIRED' || 'TOKEN_REUSED' => Failure(
            type: FailureType.auth,
            code: code,
            message: message ?? 'Your session expired. Please sign in again.',
          ),
        'FORBIDDEN' => Failure(
            type: FailureType.permission,
            code: code,
            message: message ?? "You don't have access to this.",
          ),
        'ALREADY_EXISTS' => Failure(
            type: FailureType.conflict,
            code: code,
            message: message ?? 'That account already exists. Try signing in.',
          ),
        'INSUFFICIENT_FUNDS' => Failure(
            type: FailureType.insufficientFunds,
            code: code,
            message: message ?? 'Insufficient funds for this transfer.',
          ),
        'SELF_TRANSFER' => Failure(
            type: FailureType.validation,
            code: code,
            message: message ?? "You can't send money to yourself.",
          ),
        'RECIPIENT_UNAVAILABLE' || 'WALLET_SUSPENDED' => Failure(
            type: FailureType.conflict,
            code: code,
            message: message ?? "That wallet can't receive money right now.",
          ),
        'INVALID_PIN' || 'PIN_NOT_SET' || 'PIN_LOCKED' => Failure(
            type: FailureType.auth,
            code: code,
            message: message ?? 'Incorrect transaction PIN.',
          ),
        'INVALID_QR' => Failure(
            type: FailureType.validation,
            code: code,
            message: message ?? 'That QR code isn’t valid. Scan it again.',
          ),
        'RATE_LIMITED' => Failure(
            type: FailureType.rateLimited,
            code: code,
            message: message ?? 'Too many attempts. Please wait a moment.',
            isRetryable: true,
          ),
        'PROVIDER_UNAVAILABLE' || 'PROVIDER_TIMEOUT' => Failure(
            type: FailureType.unavailable,
            code: code,
            message: message ?? 'The banking service is temporarily unavailable.',
            isRetryable: true,
          ),
        'NOT_FOUND' => Failure(
            type: FailureType.notFound,
            code: code,
            message: message ?? 'We couldn’t find that.',
          ),
        _ => Failure(
            type: FailureType.server,
            code: code,
            message: message ?? 'Something went wrong. Please try again.',
            isRetryable: true,
          ),
      };

  Failure copyWith({String? message}) => Failure(
        type: type,
        code: code,
        message: message ?? this.message,
        isRetryable: isRetryable,
      );

  @override
  List<Object?> get props => [type, code, message, isRetryable];

  @override
  String toString() => 'Failure($code): $message';
}
