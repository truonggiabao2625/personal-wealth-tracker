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

  group('Chuyển đổi Firestore', () {
    test('Asset toMap rồi fromMap giữ nguyên', () {
      final asset = Asset(
        id: 'a1',
        name: 'Tiết kiệm',
        type: AssetType.savings,
        value: 1500000,
        updatedAt: DateTime(2026, 12, 1),
        note: '6 tháng',
      );
      final copy = Asset.fromMap('a1', asset.toMap());
      expect(copy.name, 'Tiết kiệm');
      expect(copy.type, AssetType.savings);
      expect(copy.value, 1500000);
      expect(copy.updatedAt, DateTime(2026, 12, 1));
      expect(copy.note, '6 tháng');
    });

    test('Asset.fromMap: loại lạ thành Khác, số thực đổi sang int', () {
      final asset = Asset.fromMap('a', {'type': 'xyz', 'value': 12.0});
      expect(asset.type, AssetType.other);
      expect(asset.value, 12);
    });

    test('Goal toMap rồi fromMap giữ hạn chót (có hoặc không)', () {
      final goal = Goal(
        id: 'g',
        name: 'Mua xe',
        target: 500,
        saved: 100,
        deadline: DateTime(2027, 6, 1),
      );
      final copy = Goal.fromMap('g', goal.toMap());
      expect(copy.target, 500);
      expect(copy.saved, 100);
      expect(copy.deadline, DateTime(2027, 6, 1));

      const noDeadline = Goal(id: 'h', name: 'Quỹ', target: 1, saved: 0);
      expect(Goal.fromMap('h', noDeadline.toMap()).deadline, isNull);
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
          assetId: 'a',
          assetName: 'x',
          type: type,
          amount: amount,
          date: date,
        );

    test('signedAmount: nạp dương, rút âm, điều chỉnh giữ dấu', () {
      expect(tx(TransactionType.deposit, 10, DateTime(2026)).signedAmount, 10);
      expect(tx(TransactionType.withdraw, 10, DateTime(2026)).signedAmount, -10);
      expect(tx(TransactionType.adjust, -7, DateTime(2026)).signedAmount, -7);
      expect(tx(TransactionType.adjust, 7, DateTime(2026)).signedAmount, 7);
    });

    test('isCashFlow: chỉ nạp/rút là tiền thật', () {
      expect(tx(TransactionType.deposit, 1, DateTime(2026)).isCashFlow, isTrue);
      expect(tx(TransactionType.withdraw, 1, DateTime(2026)).isCashFlow, isTrue);
      expect(tx(TransactionType.adjust, 1, DateTime(2026)).isCashFlow, isFalse);
    });

    test('netFlowInMonth bỏ qua điều chỉnh giá', () {
      final items = [
        tx(TransactionType.deposit, 100, DateTime(2026, 11, 2)),
        tx(TransactionType.adjust, 5000, DateTime(2026, 11, 3)),
      ];
      expect(netFlowInMonth(items, DateTime(2026, 11, 27)), 100);
    });

    test('toMap rồi fromMap giữ nguyên dữ liệu', () {
      final original = AssetTransaction(
        id: 't9',
        assetId: 'a1',
        assetName: 'Vàng',
        type: TransactionType.adjust,
        amount: -250,
        date: DateTime(2026, 12, 3, 9, 30),
        note: 'Giá giảm',
      );
      final copy = AssetTransaction.fromMap('t9', original.toMap());
      expect(copy.assetId, 'a1');
      expect(copy.type, TransactionType.adjust);
      expect(copy.amount, -250);
      expect(copy.date, DateTime(2026, 12, 3, 9, 30));
      expect(copy.note, 'Giá giảm');
    });

    test('fromMap: loại lạ hoặc thiếu trường không làm lỗi', () {
      final item = AssetTransaction.fromMap('x', {'type': 'abc'});
      expect(item.type, TransactionType.deposit);
      expect(item.amount, 0);
      expect(item.assetName, '');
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

  group('assetValueAfter', () {
    AssetTransaction tx(TransactionType type, int amount) => AssetTransaction(
          id: 't',
          assetId: 'a',
          assetName: 'A',
          type: type,
          amount: amount,
          date: DateTime(2026, 12, 1),
        );

    test('thêm, sửa, xóa giao dịch', () {
      // Thêm nạp 300 vào tài sản đang có 1000.
      expect(assetValueAfter(1000, after: tx(TransactionType.deposit, 300)),
          1300);
      // Sửa lần rút 200 thành rút 500.
      expect(
        assetValueAfter(
          800,
          before: tx(TransactionType.withdraw, 200),
          after: tx(TransactionType.withdraw, 500),
        ),
        500,
      );
      // Xóa lần nạp 300.
      expect(assetValueAfter(1300, before: tx(TransactionType.deposit, 300)),
          1000);
    });

    test('kết quả âm khi xóa khoản nạp đã bị rút hết', () {
      expect(assetValueAfter(100, before: tx(TransactionType.deposit, 300)),
          -200);
    });
  });
}
