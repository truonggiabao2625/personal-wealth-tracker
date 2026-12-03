import 'package:finvault_mobile/data/models/asset.dart';
import 'package:finvault_mobile/data/models/asset_transaction.dart';
import 'package:finvault_mobile/data/models/goal.dart';
import 'package:flutter_test/flutter_test.dart';

Asset _asset(String id, AssetType type, int value) => Asset(
      id: id,
      name: id,
      type: type,
      value: value,
      updatedAt: DateTime(2026, 1, 1),
    );

void main() {
  group('Asset', () {
    final assets = [
      _asset('a', AssetType.gold, 100),
      _asset('b', AssetType.savings, 300),
      _asset('c', AssetType.gold, 250),
    ];

    test('totalValue cộng đúng, danh sách rỗng là 0', () {
      expect(totalValue(assets), 650);
      expect(totalValue([]), 0);
    });

    test('allocationByType gộp theo loại và xếp giảm dần', () {
      final parts = allocationByType(assets);
      expect(parts.map((e) => e.key), [AssetType.gold, AssetType.savings]);
      expect(parts.map((e) => e.value), [350, 300]);
    });
  });

  group('Goal', () {
    final now = DateTime(2026, 11, 27);

    test('progress và remaining', () {
      const goal = Goal(id: 'g', name: 'g', target: 200, saved: 50);
      expect(goal.progress, 0.25);
      expect(goal.remaining, 150);
      expect(goal.isDone, isFalse);
    });

    test('vượt mục tiêu thì progress = 1, remaining = 0', () {
      const goal = Goal(id: 'g', name: 'g', target: 100, saved: 150);
      expect(goal.progress, 1);
      expect(goal.remaining, 0);
      expect(goal.isDone, isTrue);
    });

    test('target = 0 không chia cho 0', () {
      const goal = Goal(id: 'g', name: 'g', target: 0, saved: 0);
      expect(goal.progress, 0);
    });

    test('không có hạn chót thì không tính được mỗi tháng', () {
      const goal = Goal(id: 'g', name: 'g', target: 100, saved: 0);
      expect(goal.monthsLeft(now), isNull);
      expect(goal.monthlyNeeded(now), isNull);
    });

    test('monthsLeft làm tròn lên', () {
      Goal withDeadline(DateTime d) =>
          Goal(id: 'g', name: 'g', target: 100, saved: 0, deadline: d);
      expect(withDeadline(DateTime(2027, 5, 27)).monthsLeft(now), 6);
      expect(withDeadline(DateTime(2027, 5, 28)).monthsLeft(now), 7);
    });

    test('hạn đã qua thì tính như còn 1 tháng', () {
      final goal = Goal(
        id: 'g',
        name: 'g',
        target: 100,
        saved: 40,
        deadline: DateTime(2026, 1, 1),
      );
      expect(goal.monthsLeft(now), 1);
      expect(goal.monthlyNeeded(now), 60);
    });

    test('monthlyNeeded chia đều phần còn thiếu, làm tròn lên', () {
      final goal = Goal(
        id: 'g',
        name: 'g',
        target: 1000,
        saved: 0,
        deadline: DateTime(2027, 2, 27),
      );
      expect(goal.monthlyNeeded(now), 334); // 1000 / 3 tháng
    });
  });

  group('AssetTransaction', () {
    AssetTransaction tx(TransactionType type, int amount, DateTime date) =>
        AssetTransaction(
          id: 't',
          assetName: 'x',
          type: type,
          amount: amount,
          date: date,
        );

    test('signedAmount: nạp dương, rút âm', () {
      expect(tx(TransactionType.deposit, 10, DateTime(2026)).signedAmount, 10);
      expect(tx(TransactionType.withdraw, 10, DateTime(2026)).signedAmount, -10);
    });

    test('netFlowInMonth chỉ tính giao dịch trong tháng', () {
      final items = [
        tx(TransactionType.deposit, 100, DateTime(2026, 11, 2)),
        tx(TransactionType.withdraw, 30, DateTime(2026, 11, 20)),
        tx(TransactionType.deposit, 999, DateTime(2026, 10, 31)),
        tx(TransactionType.deposit, 999, DateTime(2025, 11, 5)),
      ];
      expect(netFlowInMonth(items, DateTime(2026, 11, 27)), 70);
    });
  });
}
