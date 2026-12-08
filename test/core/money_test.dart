import 'package:flutter_test/flutter_test.dart';

import 'package:mobile_wallet_app/core/utils/money.dart';

void main() {
  group('Money', () {
    // SRS DC-03 / DR-01: money is integer paisa, never a float.
    test('formats paisa as PKR with thousands separators', () {
      expect(Money.format(123456), 'PKR 1,234.56');
      expect(Money.format(0), 'PKR 0.00');
      expect(Money.format(1000000), 'PKR 10,000.00');
      expect(Money.format(-25075), '-PKR 250.75');
    });

    test('drops .00 for whole amounts in compact mode', () {
      expect(Money.formatCompact(1000000), 'PKR 10,000');
      expect(Money.formatCompact(1000050), 'PKR 10,000.50');
    });

    test('parses user input into integer paisa', () {
      expect(Money.parseRupees('1500.50'), 150050);
      expect(Money.parseRupees('1,500'), 150000);
      expect(Money.parseRupees('0.01'), 1);
    });

    test('rejects invalid or non-positive amounts', () {
      expect(Money.parseRupees(''), isNull);
      expect(Money.parseRupees('abc'), isNull);
      expect(Money.parseRupees('0'), isNull);
      expect(Money.parseRupees('-5'), isNull);
    });

    test('rejects sub-paisa precision instead of rounding', () {
      // 10.999 PKR cannot be represented exactly. Rounding would charge the
      // user a different amount from the one they typed, so it is rejected.
      expect(Money.parseRupees('10.999'), isNull);
      expect(Money.parseRupees('0.001'), isNull);
      expect(Money.parseRupees('0.009'), isNull);
      expect(Money.parseRupees('1,500.5'), 150050,
          reason: 'a single decimal place is still exact');
    });
  });
}
