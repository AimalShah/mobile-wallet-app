import 'package:intl/intl.dart';

/// Money helpers.
///
/// Every monetary value in this app is an **integer count of paisa**
/// (1 PKR = 100 paisa). Floating point is never used for money — see SRS
/// `DC-03` / `DR-01`. Formatting happens only at the presentation edge.
abstract class Money {
  static const int paisaPerRupee = 100;

  static final NumberFormat _rupeeFormat = NumberFormat('#,##0.00', 'en_US');
  static final NumberFormat _wholeFormat = NumberFormat('#,##0', 'en_US');

  /// `123456` → `PKR 1,234.56`
  static String format(int paisa, {bool withSymbol = true}) {
    final body = _rupeeFormat.format((paisa.abs() / paisaPerRupee));
    final sign = paisa < 0 ? '-' : '';
    return withSymbol ? '${sign}PKR $body' : '$sign$body';
  }

  /// `123400` → `PKR 1,234` — drops `.00` for whole amounts in dense UI.
  static String formatCompact(int paisa) {
    final rupees = paisa.abs() / paisaPerRupee;
    final body = rupees == rupees.roundToDouble()
        ? _wholeFormat.format(rupees)
        : _rupeeFormat.format(rupees);
    final sign = paisa < 0 ? '-' : '';
    return '${sign}PKR $body';
  }

  /// `1234.56` → `123456`.
  static int toPaisa(double rupees) => (rupees * paisaPerRupee).round();

  /// Parses user input such as `"1,500.50"` into integer paisa.
  ///
  /// Returns `null` when the input is not a valid positive amount **or** when
  /// it carries more than two decimal places. Sub-paisa precision is rejected
  /// outright rather than rounded: silently charging a different amount from
  /// the one the user typed is never acceptable.
  static int? parseRupees(String input) {
    final cleaned = input.replaceAll(',', '').trim();
    if (cleaned.isEmpty) return null;

    final parts = cleaned.split('.');
    if (parts.length > 2) return null;
    if (parts.length == 2 && parts[1].length > 2) return null;

    final value = double.tryParse(cleaned);
    if (value == null || value <= 0) return null;

    final paisa = (value * paisaPerRupee).round();
    return paisa > 0 ? paisa : null;
  }

  /// `123456` → `1234.56` (no symbol), for editable amount fields.
  static String editable(int paisa) =>
      (paisa / paisaPerRupee).toStringAsFixed(2);
}
