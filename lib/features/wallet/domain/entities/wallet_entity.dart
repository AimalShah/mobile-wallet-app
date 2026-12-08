import 'package:equatable/equatable.dart';

/// A user's PKR wallet as the domain understands it.
///
/// [availableBalancePaisa] arrives already computed by the backend from the
/// ledger — the client never derives or mutates a balance itself
/// (SRS `FR-WAL-03`).
class WalletEntity extends Equatable {
  const WalletEntity({
    required this.id,
    required this.reference,
    required this.holderName,
    required this.availableBalancePaisa,
    required this.status,
    this.currency = 'PKR',
    this.dailyLimitPaisa = 0,
    this.monthlyLimitPaisa = 0,
    this.usedTodayPaisa = 0,
    this.usedThisMonthPaisa = 0,
  });

  final String id;

  /// Human-readable account reference shown to other users.
  final String reference;

  final String holderName;

  /// Integer paisa — never a double (SRS `DC-03`).
  final int availableBalancePaisa;

  /// `active`, `suspended` or `frozen`.
  final String status;

  final String currency;

  final int dailyLimitPaisa;
  final int monthlyLimitPaisa;
  final int usedTodayPaisa;
  final int usedThisMonthPaisa;

  bool get isActive => status == 'active';
  bool get canSendMoney => isActive && availableBalancePaisa > 0;

  /// Remaining daily headroom, or `null` when no limit is configured.
  int? get remainingDailyPaisa =>
      dailyLimitPaisa <= 0 ? null : (dailyLimitPaisa - usedTodayPaisa).clamp(0, dailyLimitPaisa);

  int? get remainingMonthlyPaisa =>
      monthlyLimitPaisa <= 0
          ? null
          : (monthlyLimitPaisa - usedThisMonthPaisa).clamp(0, monthlyLimitPaisa);

  /// Human-readable reason the wallet cannot send, or `null` if it can.
  String? get blockedReason {
    if (status == 'suspended') return 'Your wallet is suspended.';
    if (status == 'frozen') return 'Your wallet is frozen.';
    if (availableBalancePaisa <= 0) return 'Your balance is zero.';
    return null;
  }

  @override
  List<Object?> get props => [
        id,
        reference,
        holderName,
        availableBalancePaisa,
        status,
        currency,
        dailyLimitPaisa,
        monthlyLimitPaisa,
        usedTodayPaisa,
        usedThisMonthPaisa,
      ];
}
