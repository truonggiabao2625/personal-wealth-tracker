import 'package:finvault_mobile/core/theme/app_theme.dart';
import 'package:finvault_mobile/data/models/asset.dart';
import 'package:finvault_mobile/features/goals/screens/goal_form_screen.dart';
import 'package:finvault_mobile/features/reports/screens/compound_calculator_screen.dart';
import 'package:finvault_mobile/features/reports/screens/target_allocation_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// Mở [screen] từ một trang trống, để thử được cả nút quay lại.
Future<void> _open(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('trang đầu')),
        routes: [GoRoute(path: 'man', builder: (_, _) => screen)],
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(theme: AppTheme.light, routerConfig: router),
  );
  router.push('/man');
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('máy tính lãi kép tính lại khi đổi số', (tester) async {
    await _open(tester, const CompoundCalculatorScreen(initialAmount: 1000000));
    expect(tester.takeException(), isNull);
    expect(find.text('Năm 1'), findsOneWidget);

    // Không gửi thêm, lãi 0%: số dư năm 1 đúng bằng số ban đầu.
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(1), '0');
    await tester.enterText(fields.at(2), '0');
    await tester.pumpAndSettle();
    expect(find.textContaining('1.000.000'), findsWidgets);

    await tester.enterText(fields.at(2), '200');
    await tester.pumpAndSettle();
    expect(find.text('Năm 1'), findsNothing);
  });

  testWidgets('đặt tỷ trọng: tổng không vượt quá 100%', (tester) async {
    await _open(
      tester,
      const TargetAllocationScreen(
        initial: {AssetType.gold: 60, AssetType.cash: 35},
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('95%'), findsOneWidget);

    final plus = find.byIcon(Icons.add_rounded);
    for (var i = 0; i < 3; i++) {
      await tester.tap(plus.first, warnIfMissed: false);
      await tester.pumpAndSettle();
    }
    expect(find.text('100%'), findsOneWidget);
  });

  testWidgets('form: chưa sửa gì thì thoát luôn', (tester) async {
    await _open(tester, GoalFormScreen(assets: Stream.value(const [])));
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('trang đầu'), findsOneWidget);
  });

  testWidgets('form: đã sửa thì hỏi lại trước khi thoát', (tester) async {
    await _open(tester, GoalFormScreen(assets: Stream.value(const [])));
    await tester.tap(find.text('+10 tr'));
    await tester.pumpAndSettle();

    // Chọn ở lại: form và số đã nhập vẫn còn.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextButton),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('10.000.000'), findsOneWidget);

    // Chọn thoát.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(FilledButton),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('trang đầu'), findsOneWidget);
  });

  testWidgets('form: bỏ trống ô bắt buộc thì không lưu', (tester) async {
    await _open(tester, GoalFormScreen(assets: Stream.value(const [])));
    await tester.tap(find.widgetWithText(FilledButton, 'Thêm mục tiêu'));
    await tester.pumpAndSettle();
    // Vẫn ở lại form và có báo lỗi, không gọi tới Firebase.
    expect(tester.takeException(), isNull);
    expect(find.byType(GoalFormScreen), findsOneWidget);
    expect(find.text('trang đầu'), findsNothing);
  });
}
