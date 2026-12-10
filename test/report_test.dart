import 'package:finvault_mobile/data/models/asset.dart';
import 'package:finvault_mobile/data/models/asset_transaction.dart';
import 'package:finvault_mobile/data/models/report.dart';
import 'package:finvault_mobile/features/reports/widgets/report_charts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

AssetTransaction _tx(
  String assetId,
  TransactionType type,
  int amount,
  DateTime date,
) {
  return AssetTransaction(
    id: '',
    assetId: assetId,
    assetName: assetId,
    type: type,
    amount: amount,
    date: date,
  );
}

Asset _asset(String id, int value) => Asset(
  id: id,
  name: id,
  type: AssetType.gold,
  value: value,
  updatedAt: DateTime(2026, 12, 1),
);

void main() {
  group('growthSeries', () {
    final now = DateTime(2026, 12, 10, 15);

    test(
      'lấp ngày trống bằng giá trị gần nhất, hôm nay dùng giá trị hiện tại',
      () {
        final series = growthSeries(
          [
            NetWorthPoint(date: DateTime(2026, 12, 1), total: 100),
            NetWorthPoint(date: DateTime(2026, 12, 6), total: 150),
            NetWorthPoint(date: DateTime(2026, 12, 8), total: 120),
          ],
          now,
          7,
          currentTotal: 200,
        );
        expect(series.length, 7);
        expect(series.first.date, DateTime(2026, 12, 4));
        expect(
          [for (final p in series) p.total],
          [100, 100, 150, 150, 120, 120, 200],
        );
      },
    );

    test('bỏ các ngày trước bản ghi đầu tiên', () {
      final series = growthSeries(
        [NetWorthPoint(date: DateTime(2026, 12, 9), total: 50)],
        now,
        30,
        currentTotal: 80,
      );
      expect([for (final p in series) p.total], [50, 80]);
    });

    test('chưa có lịch sử thì chỉ có hôm nay', () {
      final series = growthSeries([], now, 7, currentTotal: 10);
      expect(series.length, 1);
      expect(series.single.total, 10);
    });
  });

  test('profitByAsset chỉ tính điều chỉnh giá, lãi nhiều nhất lên đầu', () {
    final d = DateTime(2026, 12, 1);
    final items = profitByAsset(
      [_asset('vang', 1200), _asset('co-phieu', 900), _asset('tiet-kiem', 0)],
      [
        _tx('vang', TransactionType.deposit, 500, d),
        _tx('vang', TransactionType.adjust, 300, d),
        _tx('vang', TransactionType.adjust, -100, d),
        _tx('co-phieu', TransactionType.adjust, -100, d),
        _tx('co-phieu', TransactionType.withdraw, 200, d),
      ],
    );
    expect(
      [for (final i in items) i.asset.id],
      ['vang', 'tiet-kiem', 'co-phieu'],
    );
    expect(items[0].profit, 200);
    expect(items[0].invested, 1000);
    expect(items[0].rate, closeTo(0.2, 1e-9));
    expect(items[2].profit, -100);
    expect(items[2].invested, 1000);
    expect(items[1].rate, isNull);
  });

  test('monthlySummaries gom theo tháng, có cả tháng trống', () {
    final now = DateTime(2026, 2, 15);
    final months = monthlySummaries(
      [
        _tx('a', TransactionType.deposit, 1000, DateTime(2026, 2, 3)),
        _tx('a', TransactionType.withdraw, 300, DateTime(2026, 2, 9)),
        _tx('a', TransactionType.adjust, -50, DateTime(2026, 2, 10)),
        _tx('a', TransactionType.deposit, 400, DateTime(2025, 12, 31)),
        _tx('a', TransactionType.deposit, 999, DateTime(2025, 8, 1)),
      ],
      now,
      months: 3,
    );
    expect(
      [for (final m in months) m.month],
      [DateTime(2025, 12), DateTime(2026, 1), DateTime(2026, 2)],
    );
    expect(months[0].inflow, 400);
    expect(months[1].totalChange, 0);
    expect(months[2].inflow, 1000);
    expect(months[2].outflow, 300);
    expect(months[2].priceChange, -50);
    expect(months[2].netFlow, 700);
    expect(months[2].totalChange, 650);
  });

  testWidgets('vẽ biểu đồ đường và biểu đồ cột không lỗi', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              GrowthLineChart(
                values: [100, 120, 90, 150],
                lineColor: Colors.black,
                endColor: Colors.orange,
                gridColor: Colors.grey,
              ),
              GrowthLineChart(
                values: [100, 100],
                lineColor: Colors.black,
                endColor: Colors.orange,
                gridColor: Colors.grey,
              ),
              MonthlyBarChart(
                bars: [
                  MonthBar(label: 'T11', inflow: 0, outflow: 0),
                  MonthBar(label: 'T12', inflow: 500, outflow: 200),
                ],
                inColor: Colors.black,
                outColor: Colors.orange,
                gridColor: Colors.grey,
                labelStyle: TextStyle(fontSize: 10),
              ),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(CustomPaint), findsWidgets);
  });
}
