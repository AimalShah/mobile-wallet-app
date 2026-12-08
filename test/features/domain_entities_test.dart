import 'package:flutter_test/flutter_test.dart';

import 'package:mobile_wallet_app/features/auth/domain/entities/user_entity.dart';
import 'package:mobile_wallet_app/features/wallet/domain/entities/wallet_entity.dart';

void main() {
  group('WalletEntity', () {
    WalletEntity wallet({
      int balance = 100000,
      String status = 'active',
      int dailyLimit = 0,
      int usedToday = 0,
    }) =>
        WalletEntity(
          id: 'w1',
          reference: 'WLT-0001',
          holderName: 'Ali Khan',
          availableBalancePaisa: balance,
          status: status,
          dailyLimitPaisa: dailyLimit,
          usedTodayPaisa: usedToday,
        );

    test('is sendable only when active with a positive balance', () {
      expect(wallet().canSendMoney, isTrue);
      expect(wallet(balance: 0).canSendMoney, isFalse);
      expect(wallet(status: 'suspended').canSendMoney, isFalse);
      expect(wallet(status: 'frozen').canSendMoney, isFalse);
    });

    test('explains why sending is blocked', () {
      expect(wallet(status: 'suspended').blockedReason, isNotNull);
      expect(wallet(status: 'frozen').blockedReason, isNotNull);
      expect(wallet(balance: 0).blockedReason, isNotNull);
      expect(wallet().blockedReason, isNull);
    });

    test('computes remaining daily headroom against the limit', () {
      expect(
        wallet(dailyLimit: 50000, usedToday: 20000).remainingDailyPaisa,
        30000,
      );
      expect(wallet(dailyLimit: 0).remainingDailyPaisa, isNull);
      expect(
        wallet(dailyLimit: 1000, usedToday: 5000).remainingDailyPaisa,
        0,
        reason: 'never reports a negative headroom',
      );
    });
  });

  group('UserEntity', () {
    const user = UserEntity(
      id: 'u1',
      fullName: 'Ali',
      email: 'ali@example.com',
      phone: '03001234567',
    );

    test('only admins hold the admin role', () {
      expect(user.isAdmin, isFalse);
      expect(user.copyWith(role: 'admin').isAdmin, isTrue);
    });

    test('copyWith leaves unspecified fields untouched', () {
      final updated = user.copyWith(fullName: 'Ali Khan');
      expect(updated.fullName, 'Ali Khan');
      expect(updated.email, 'ali@example.com');
      expect(updated.id, 'u1');
    });

    test('entities are value-equal', () {
      const same = UserEntity(
        id: 'u1',
        fullName: 'Ali',
        email: 'ali@example.com',
        phone: '03001234567',
      );
      expect(user, same);
      expect(user.copyWith(role: 'admin'), isNot(same));
    });
  });
}
