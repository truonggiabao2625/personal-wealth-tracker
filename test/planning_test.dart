import 'package:finvault_mobile/core/theme/app_theme.dart';
import 'package:finvault_mobile/data/models/asset.dart';
import 'package:finvault_mobile/data/models/asset_transaction.dart';
import 'package:finvault_mobile/data/models/goal.dart';
import 'package:finvault_mobile/data/models/projection.dart';
import 'package:finvault_mobile/data/models/report.dart';
import 'package:finvault_mobile/data/models/user_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Asset _asset(String id, AssetType type, int value) => Asset(
  id: id,
  name: id,
  type: type,
  value: value,
  updatedAt: DateTime(2026, 1, 1),
);

AssetTransaction _tx(
  String assetId,
  TransactionType type,
  int amount,
  DateTime date,
) => AssetTransaction(
  id: '',
  assetId: assetId,
  assetName: assetId,
  type: type,
  amount: amount,
  date: date,
);

void main() {
  group('assetValueHistory', () {
    test('dựng lại giá trị sau từng giao dịch, cũ nhất trước', () {
      final asset = _asset('a', AssetType.gold, 6000000);
      final points = assetValueHistory(asset, [
        _tx('a', TransactionType.adjust, -500000, DateTime(2026, 3, 1)),
        _tx('b', TransactionType.deposit, 9999, DateTime(2026, 2, 1)),
        _tx('a', TransactionType.deposit, 1500000, DateTime(2026, 2, 1)),
      ]);
      expect([for (final p in points) p.total], [5000000, 6500000, 6000000]);
      expect(points.first.date, DateTime(2026, 2, 1));
    });

    test('không có giao dịch thì chỉ có giá trị hiện tại', () {
      final points = assetValueHistory(_asset('a', AssetType.cash, 100), []);
      expect(points.single.total, 100);
    });
  });

  group('linkGoalsToAssets', () {
    test('mục tiêu liên kết lấy giá trị tài sản, còn lại giữ nguyên', () {
      final goals = [
        const Goal(id: '1', name: 'Xe', target: 10, saved: 1, assetId: 'a'),
        const Goal(id: '2', name: 'Nhà', target: 10, saved: 3),
        const Goal(id: '3', name: 'Cũ', target: 10, saved: 4, assetId: 'x'),
      ];
      final linked = linkGoalsToAssets(goals, [
        _asset('a', AssetType.savings, 8),
      ]);
      expect([for (final g in linked) g.saved], [8, 3, 4]);
      expect(linked.first.assetId, 'a');
    });

    test('giá trị âm tính là 0', () {
      final linked = linkGoalsToAssets(
        [const Goal(id: '1', name: 'X', target: 10, saved: 5, assetId: 'a')],
        [_asset('a', AssetType.cash, -3)],
      );
      expect(linked.single.saved, 0);
    });

    test('đọc/ghi assetId qua Firestore map', () {
      const goal = Goal(id: '1', name: 'X', target: 10, saved: 0, assetId: 'a');
      expect(Goal.fromMap('1', goal.toMap()).assetId, 'a');
      expect(Goal.fromMap('1', {'assetId': ''}).assetId, isNull);
    });
  });

  group('compoundProjection', () {
    test('lãi 0% chỉ cộng dồn tiền gốc', () {
      final rows = compoundProjection(
        initial: 1000,
        monthly: 100,
        annualRate: 0,
        years: 2,
      );
      expect(rows.length, 2);
      expect(rows.last.balance, 1000 + 2400);
      expect(rows.last.interest, 0);
    });

    test('100 triệu, 12%/năm ghép tháng, 1 năm ≈ 112,68 triệu', () {
      final row = compoundProjection(
        initial: 100000000,
        monthly: 0,
        annualRate: 0.12,
        years: 1,
      ).single;
      expect(row.balance, closeTo(112682503, 2));
      expect(row.contributed, 100000000);
    });
  });

  group('allocationDrift', () {
    final assets = [
      _asset('v', AssetType.gold, 60),
      _asset('s', AssetType.savings, 40),
    ];

    test('so với mục tiêu, lệch nhiều nhất lên đầu', () {
      final drifts = allocationDrift(assets, {
        AssetType.gold: 40,
        AssetType.savings: 50,
        AssetType.stock: 10,
      });
      expect(drifts.first.type, AssetType.gold);
      expect(drifts.first.diff, 20);
      expect(drifts.first.isOff(), isTrue);
      final stock = drifts.firstWhere((d) => d.type == AssetType.stock);
      expect(stock.currentPercent, 0);
      expect(stock.isOff(), isTrue);
    });

    test('chưa đặt mục tiêu hoặc chưa có tài sản thì rỗng', () {
      expect(allocationDrift(assets, {}), isEmpty);
      expect(allocationDrift([], {AssetType.gold: 100}), isEmpty);
    });

    test('UserPreferences đọc tỷ trọng và giao diện, bỏ giá trị lạ', () {
      final prefs = UserPreferences.fromMap({
        'theme': 'dark',
        'targetAllocation': {'gold': 40, 'savings': 60, 'unknown': 5},
      });
      expect(prefs.theme, ThemePreference.dark);
      expect(prefs.targetAllocation, {
        AssetType.gold: 40,
        AssetType.savings: 60,
      });
      expect(UserPreferences.fromMap(null).theme, ThemePreference.system);
    });
  });

  test('theme tối dùng nền tối và màu tăng/giảm riêng', () {
    expect(AppTheme.dark.brightness, Brightness.dark);
    expect(AppTheme.dark.extension<AppColors>(), AppColors.dark);
    expect(AppTheme.light.extension<AppColors>(), AppColors.light);
  });
}
