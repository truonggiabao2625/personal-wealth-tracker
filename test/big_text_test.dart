import 'package:finvault_mobile/core/theme/app_theme.dart';
import 'package:finvault_mobile/data/models/asset.dart';
import 'package:finvault_mobile/data/models/report.dart';
import 'package:finvault_mobile/features/auth/screens/login_screen.dart';
import 'package:finvault_mobile/features/reports/screens/compound_calculator_screen.dart';
import 'package:finvault_mobile/features/reports/screens/target_allocation_screen.dart';
import 'package:finvault_mobile/features/reports/widgets/growth_card.dart';
import 'package:finvault_mobile/features/reports/widgets/profit_card.dart';
import 'package:finvault_mobile/shared/widgets/name_amount_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Người lớn tuổi hay để chữ điện thoại to: màn hình không được tràn.
/// Font dùng khi chạy test rộng gần gấp đôi font thật của app, nên thử 1,3 lần
/// ở đây đã chặt hơn 2 lần trên điện thoại.

Future<void> _pump(WidgetTester tester, Widget screen, double scale) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: MediaQuery.withClampedTextScaling(
        minScaleFactor: scale,
        maxScaleFactor: scale,
        child: screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Widget _card(Widget card) => Scaffold(body: SingleChildScrollView(child: card));

void main() {
  final house = Asset(
    id: 'a1',
    name: 'Căn hộ Thủ Đức',
    type: AssetType.realEstate,
    value: 2500000000,
    updatedAt: DateTime(2026, 12, 1),
  );
  final screens = <String, Widget>{
    'đăng nhập': const LoginScreen(),
    'máy tính lãi kép': const CompoundCalculatorScreen(
      initialAmount: 2500000000,
    ),
    'đặt tỷ trọng': const TargetAllocationScreen(initial: {AssetType.gold: 60}),
    'lãi/lỗ': _card(
      ProfitCard(items: [AssetProfit(asset: house, profit: 25000000)]),
    ),
    'tăng trưởng': _card(
      GrowthCard(
        history: const [],
        currentTotal: 2500000000,
        now: DateTime(2026, 12, 17),
      ),
    ),
  };
  for (final MapEntry(key: name, value: screen) in screens.entries) {
    for (final scale in [1.0, 1.3, 1.5]) {
      testWidgets('$name không tràn khi chữ to $scale lần', (tester) async {
        await _pump(tester, screen, scale);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('chữ to thì số tiền xuống dòng dưới tên', (tester) async {
    const row = Scaffold(
      body: NameAmountRow(name: Text('Tiền mặt'), amount: Text('5 đ')),
    );
    double top(String text) => tester.getTopLeft(find.text(text)).dy;

    await _pump(tester, row, 1);
    expect(top('5 đ'), top('Tiền mặt'));

    await _pump(tester, row, 1.5);
    expect(top('5 đ'), greaterThan(top('Tiền mặt')));
  });
}
