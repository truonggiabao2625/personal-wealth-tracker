import 'package:finvault_mobile/core/theme/app_theme.dart';
import 'package:finvault_mobile/data/models/asset.dart';
import 'package:finvault_mobile/data/models/asset_transaction.dart';
import 'package:finvault_mobile/features/goals/screens/goal_form_screen.dart';
import 'package:finvault_mobile/features/transactions/widgets/transaction_tile.dart';
import 'package:finvault_mobile/shared/widgets/animated_branch_container.dart';
import 'package:finvault_mobile/shared/widgets/empty_state.dart';
import 'package:finvault_mobile/shared/widgets/form_helpers.dart';
import 'package:finvault_mobile/shared/widgets/home_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

Widget _wrap(Widget child, {Size size = const Size(412, 915), double textScale = 1.0}) {
  return MediaQuery(
    data: MediaQueryData(
      size: size,
      textScaler: TextScaler.linear(textScale),
    ),
    child: MaterialApp(
      theme: AppTheme.light,
      home: child,
    ),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('QuickAmountChips cộng dồn số tiền định dạng VND', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _wrap(Scaffold(body: QuickAmountChips(controller: controller))),
    );

    await tester.tap(find.text('+1 tr'));
    await tester.pump();
    expect(controller.text, '1.000.000');

    await tester.tap(find.text('+5 tr'));
    await tester.pump();
    expect(controller.text, '6.000.000');
  });

  testWidgets('EmptyState hiển thị nút hành động và gọi callback', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: EmptyState(
            icon: Icons.flag_outlined,
            title: 'Trống',
            message: 'Thông điệp gợi ý',
            actionLabel: 'Thêm ngay',
            onAction: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Trống'), findsOneWidget);
    expect(find.text('Thông điệp gợi ý'), findsOneWidget);
    await tester.tap(find.text('Thêm ngay'));
    await tester.pump();
    expect(tapped, isTrue);
  });

  testWidgets('TransactionTile mở bottom sheet chi tiết khi bấm', (tester) async {
    final tx = AssetTransaction(
      id: 't1',
      assetId: 'a1',
      assetName: 'Vàng SJC',
      type: TransactionType.deposit,
      amount: 8400000,
      date: DateTime(2026, 12, 1),
      note: 'Mua thêm 1 chỉ để dành',
    );

    await tester.pumpWidget(
      _wrap(Scaffold(body: TransactionTile(item: tx))),
    );

    await tester.tap(find.byType(TransactionTile));
    await tester.pumpAndSettle();

    expect(find.text('Ngày giao dịch'), findsOneWidget);
    expect(find.text('01/12/2026'), findsOneWidget);
    expect(find.text('Ghi chú'), findsOneWidget);
    expect(find.text('Mua thêm 1 chỉ để dành'), findsOneWidget);
  });

  testWidgets('GoalFormScreen cập nhật xem trước tiến độ khi nhập tiền',
      (tester) async {
    await tester.pumpWidget(
      _wrap(GoalFormScreen(assets: Stream.value(const <Asset>[]))),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tiến độ dự kiến'), findsNothing);

    await tester.tap(find.text('+10 tr'));
    await tester.pumpAndSettle();

    expect(find.text('Tiến độ dự kiến'), findsOneWidget);
  });

  testWidgets('AnimatedBranchContainer chuyển tab mượt và giữ trạng thái',
      (tester) async {
    var currentIndex = 0;

    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (context, setState) {
            return Scaffold(
              body: AnimatedBranchContainer(
                currentIndex: currentIndex,
                children: const [
                  _CounterTab(label: 'Tab 0'),
                  _CounterTab(label: 'Tab 1'),
                ],
              ),
              bottomNavigationBar: NavigationBar(
                selectedIndex: currentIndex,
                onDestinationSelected: (i) => setState(() => currentIndex = i),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home),
                    label: 'Tab A',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.settings),
                    label: 'Tab B',
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Tab 0: 0'));
    await tester.pump();
    expect(find.text('Tab 0: 1'), findsOneWidget);

    await tester.tap(find.text('Tab B'));
    await tester.pump(const Duration(milliseconds: 110));
    expect(find.text('Tab 1: 0'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Tab 1: 0'), findsOneWidget);

    await tester.tap(find.text('Tab A'));
    await tester.pumpAndSettle();
    expect(find.text('Tab 0: 1'), findsOneWidget);
  });

  testWidgets('HomeShell + StatefulShellRoute chuyển đủ 4 tab không lỗi',
      (tester) async {
    final router = GoRouter(
      initialLocation: '/tong-quan',
      routes: [
        StatefulShellRoute(
          builder: (context, state, navigationShell) =>
              HomeShell(navigationShell: navigationShell),
          navigatorContainerBuilder: (context, navigationShell, children) =>
              AnimatedBranchContainer(
            currentIndex: navigationShell.currentIndex,
            children: children,
          ),
          branches: [
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/tong-quan',
                builder: (_, _) => const Center(child: Text('Nội dung Tổng quan')),
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/tai-san',
                builder: (_, _) => const Center(child: Text('Nội dung Tài sản')),
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/muc-tieu',
                builder: (_, _) => const Center(child: Text('Nội dung Mục tiêu')),
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/cai-dat',
                builder: (_, _) => const Center(child: Text('Nội dung Cài đặt')),
              ),
            ]),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nội dung Tổng quan'), findsOneWidget);

    await tester.tap(find.text('Tài sản'));
    await tester.pumpAndSettle();
    expect(find.text('Nội dung Tài sản'), findsOneWidget);

    await tester.tap(find.text('Mục tiêu'));
    await tester.pumpAndSettle();
    expect(find.text('Nội dung Mục tiêu'), findsOneWidget);

    await tester.tap(find.text('Cài đặt'));
    await tester.pumpAndSettle();
    expect(find.text('Nội dung Cài đặt'), findsOneWidget);
  });
}

class _CounterTab extends StatefulWidget {
  const _CounterTab({required this.label});
  final String label;

  @override
  State<_CounterTab> createState() => _CounterTabState();
}

class _CounterTabState extends State<_CounterTab> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton(
        onPressed: () => setState(() => _count++),
        child: Text('${widget.label}: $_count'),
      ),
    );
  }
}
