import '../../domain/entities/wallet_entity.dart';

/// Wire representation of [WalletEntity].
///
/// The only place that knows the JSON field names for this feature.
class WalletModel extends WalletEntity {
  const WalletModel({
    required super.id,
    required super.reference,
    required super.holderName,
    required super.availableBalancePaisa,
    required super.status,
    super.currency,
    super.dailyLimitPaisa,
    super.monthlyLimitPaisa,
    super.usedTodayPaisa,
    super.usedThisMonthPaisa,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) => WalletModel(
        id: _str(json, ['id', 'wallet_id']) ?? '',
        reference: _str(json, ['reference', 'wallet_reference', 'ref']) ?? '',
        holderName: _str(json, ['holder_name', 'full_name', 'name']) ?? '',
        availableBalancePaisa:
            _int(json, ['available_balance', 'balance', 'balance_paisa']) ?? 0,
        status: _str(json, ['status']) ?? 'active',
        currency: _str(json, ['currency']) ?? 'PKR',
        dailyLimitPaisa: _int(json, ['daily_limit', 'daily_limit_paisa']) ?? 0,
        monthlyLimitPaisa:
            _int(json, ['monthly_limit', 'monthly_limit_paisa']) ?? 0,
        usedTodayPaisa:
            _int(json, ['used_today', 'used_today_paisa']) ?? 0,
        usedThisMonthPaisa:
            _int(json, ['used_this_month', 'used_this_month_paisa']) ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'reference': reference,
        'holder_name': holderName,
        'available_balance': availableBalancePaisa,
        'status': status,
        'currency': currency,
        'daily_limit': dailyLimitPaisa,
        'monthly_limit': monthlyLimitPaisa,
        'used_today': usedTodayPaisa,
        'used_this_month': usedThisMonthPaisa,
      };

  static String? _str(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is String && value.isNotEmpty) return value;
    }
    return null;
  }

  /// Reads an integer amount, tolerating a server that sends a string.
  static int? _int(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is int) return value;
      if (value is String) return int.tryParse(value);
      // A float is accepted only because it is a whole number of paisa.
      if (value is double && value == value.roundToDouble()) {
        return value.round();
      }
    }
    return null;
  }
}
