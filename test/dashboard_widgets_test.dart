import 'package:finvault_mobile/core/theme/app_theme.dart';
import 'package:finvault_mobile/data/models/asset.dart';
import 'package:finvault_mobile/data/models/asset_transaction.dart';
import 'package:finvault_mobile/data/models/report.dart';
import 'package:finvault_mobile/features/dashboard/widgets/allocation_card.dart';
import 'package:finvault_mobile/features/dashboard/widgets/net_worth_card.dart';
import 'package:finvault_mobile/features/dashboard/widgets/quick_actions_row.dart';
import 'package:finvault_mobile/features/reports/widgets/monthly_card.dart';
import 'package:finvault_mobile/features/reports/widgets/profit_card.dart';
import 'package:finvault_mobile/features/transactions/widgets/transaction_tile.dart';
import 'package:finvault_mobile/shared/widgets/hint_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  ThemeData? theme,
  double width = 411,
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 2400);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? AppTheme.light,
      home: MediaQuery(
        data: MediaQueryData(
          size: Size(width, 2400),
          textScaler: TextScaler.linear(textScale),
        ),
        child: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Asset _asset(AssetType type, int value) => Asset(
  id: type.name,
  name: type.label,
  type: type,
  value: value,
  updatedAt: DateTime(2026, 12, 1),
);

NetWorthCard _hero({
  int profit = 0,
  double? rate,
  int flow = 0,
  List<int> trend = const [5, 5, 5],
}) => NetWorthCard(
  total: 16000000,
  trend: trend,
  profit: profit,
  profitRate: rate,
  monthFlow: flow,
);

Color? _colorOf(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.color;

void main() {
  final allTypes = [
    for (final type in AssetType.values) _asset(type, 12345678900),
  ];

  group('thẻ tổng tài sản', () {
    testWidgets('hiện lãi bằng màu xanh, bấm ẩn thì giấu hết số', (
      tester,
    ) async {
      await _pump(tester, _hero(profit: 1000000, rate: 0.067, flow: 2000000));
      const line = 'Lãi +1.000.000 ₫ (+6,7%)';
      expect(_colorOf(tester, line), AppColors.dark.gain);
      expect(find.textContaining('+2.000.000'), findsOneWidget);

      await tester.tap(find.byType(IconButton));
      await tester.pumpAndSettle();
      expect(find.textContaining('000'), findsNothing);
    });

    testWidgets('lỗ màu đỏ; giao diện tối lấy bộ màu ngược lại', (
      tester,
    ) async {
      await _pump(
        tester,
        _hero(profit: -500000, rate: -0.1),
        theme: AppTheme.dark,
      );
      const line = 'Lỗ -500.000 ₫ (-10,0%)';
      expect(_colorOf(tester, line), AppColors.light.loss);
      expect(find.byIcon(Icons.trending_down_rounded), findsOneWidget);
    });

    testWidgets('không lãi không lỗ, không nạp rút', (tester) async {
      await _pump(tester, _hero());
      expect(find.textContaining('Lãi'), findsNothing);
      expect(find.text('Tháng này chưa nạp hoặc rút'), findsOneWidget);
    });

    testWidgets('biểu đồ nhỏ chỉ hiện khi tổng có thay đổi', (tester) async {
      final sparkline = find.bySemanticsLabel(RegExp('30 ngày'));
      await _pump(tester, _hero(trend: const [5, 5, 5]));
      expect(sparkline, findsNothing);
      await _pump(tester, _hero(trend: const [5, 6, 9]));
      expect(sparkline, findsOneWidget);
    });
  });

  testWidgets('phân bổ: bấm một loại thì giữa vòng hiện tỷ trọng', (
    tester,
  ) async {
    await _pump(
      tester,
      AllocationCard(
        assets: [_asset(AssetType.gold, 25), _asset(AssetType.stock, 75)],
      ),
    );
    expect(find.text('2 nhóm'), findsOneWidget);
    expect(find.text('25%'), findsOneWidget);
    await tester.tap(find.text('Vàng'));
    await tester.pumpAndSettle();
    expect(find.text('2 nhóm'), findsNothing);
    expect(find.text('25%'), findsNWidgets(2));
  });

  for (final (width, scale) in [(320.0, 1.0), (411.0, 1.3), (360.0, 2.0)]) {
    testWidgets('không tràn chữ: rộng $width, chữ x$scale', (tester) async {
      await _pump(
        tester,
        Column(
          children: [
            _hero(profit: 98765432100, rate: 1.5, flow: -12345678900),
            const QuickActionsRow(),
            AllocationCard(assets: allTypes),
            HintTile(
              icon: Icons.flag_outlined,
              title: 'Đặt mục tiêu mới',
              message: 'Biết mỗi tháng cần để dành bao nhiêu',
              onTap: () {},
            ),
          ],
        ),
        width: width,
        textScale: scale,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('dòng giao dịch: ngày đứng trước ghi chú', (tester) async {
    await _pump(
      tester,
      TransactionTile(
        item: AssetTransaction(
          id: '1',
          assetId: 'a',
          assetName: 'SJC',
          type: TransactionType.deposit,
          amount: 12000000,
          date: DateTime(2020, 3, 5),
          note: 'Lương tháng 3',
        ),
      ),
    );
    expect(find.text('05/03/2020 · Lương tháng 3'), findsOneWidget);
  });

  group('thống kê theo tháng', () {
    AssetTransaction tx(TransactionType type, int month, int amount) =>
        AssetTransaction(
          id: '$type$month',
          assetId: 'a',
          assetName: 'SJC',
          type: type,
          amount: amount,
          date: DateTime(2026, month, 5),
        );
    final now = DateTime(2026, 12, 17);

    testWidgets('chỉ liệt kê tháng có giao dịch', (tester) async {
      await _pump(
        tester,
        MonthlyCard(
          summaries: monthlySummaries([
            tx(TransactionType.deposit, 12, 5000),
            tx(TransactionType.withdraw, 10, 2000),
          ], now),
        ),
      );
      expect(find.text('Tháng 12/2026'), findsOneWidget);
      expect(find.text('Tháng 10/2026'), findsOneWidget);
      expect(find.text('Tháng 11/2026'), findsNothing);
      expect(find.text('Các tháng khác không có giao dịch.'), findsOneWidget);
    });

    testWidgets('chưa có giao dịch nào thì chỉ hiện một câu', (tester) async {
      await _pump(
        tester,
        MonthlyCard(summaries: monthlySummaries(const [], now)),
      );
      expect(find.textContaining('Chưa có khoản nạp/rút'), findsOneWidget);
      expect(find.textContaining('Tháng'), findsNothing);
      expect(find.text('Các tháng khác không có giao dịch.'), findsNothing);
    });
  });

  test('cộng lãi/lỗ nhiều tài sản', () {
    final total = totalProfitOf([
      AssetProfit(asset: _asset(AssetType.stock, 11500000), profit: 1500000),
      AssetProfit(asset: _asset(AssetType.gold, 4500000), profit: -500000),
    ]);
    expect(total.profit, 1000000);
    expect(total.rate, closeTo(1 / 15, 1e-9));
    expect(totalProfitOf(const []).rate, isNull);
  });

  testWidgets('số 0 không tô màu lãi', (tester) async {
    await _pump(
      tester,
      ProfitCard(
        items: [AssetProfit(asset: _asset(AssetType.cash, 100), profit: 0)],
      ),
    );
    for (final text in tester.widgetList<Text>(find.text('0 ₫'))) {
      expect(text.style?.color, AppColors.light.neutral);
    }
  });
}
