import 'package:finvault_mobile/core/theme/app_theme.dart';
import 'package:finvault_mobile/core/utils/search_text.dart';
import 'package:finvault_mobile/data/models/asset_transaction.dart';
import 'package:finvault_mobile/features/transactions/screens/transactions_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

AssetTransaction _tx(
  String name,
  DateTime date, {
  String note = '',
  TransactionType type = TransactionType.deposit,
  int amount = 1000,
}) => AssetTransaction(
  id: '$name$date',
  assetId: name,
  assetName: name,
  type: type,
  amount: amount,
  date: date,
  note: note,
);

final _items = [
  _tx('Vàng SJC', DateTime(2026, 11, 20), amount: 7000),
  _tx('Sổ tiết kiệm', DateTime(2026, 11, 5), note: 'Lương tháng 11'),
  _tx('Vàng SJC', DateTime(2025, 11, 3), type: TransactionType.withdraw),
];

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('searchKey bỏ dấu, kể cả dấu gõ tách rời', () {
    expect(searchKey('  Vàng ĐẸP Ưỡn '), 'vang dep uon');
    expect(searchKey('Vàng'), 'vang');
  });

  test('filterTransactions tìm theo tên, ghi chú và tháng', () {
    expect(filterTransactions(_items), hasLength(3));
    expect(filterTransactions(_items, query: 'vang'), hasLength(2));
    expect(filterTransactions(_items, query: 'LUONG'), hasLength(1));
    expect(
      filterTransactions(_items, query: 'vàng', month: DateTime(2026, 11)),
      hasLength(1),
    );
    expect(filterTransactions(_items, query: 'bitcoin'), isEmpty);
  });

  test('transactionMonths không trùng, mới nhất lên đầu', () {
    expect(transactionMonths(_items), [DateTime(2026, 11), DateTime(2025, 11)]);
  });

  testWidgets('màn lịch sử: lọc tháng, tìm kiếm, xóa bộ lọc', (tester) async {
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: TransactionsScreen(watch: () => Stream.value(_items)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Tất cả (3)'), findsOneWidget);

    await tester.tap(find.text('Mọi tháng'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tháng 11/2026').last);
    await tester.pumpAndSettle();
    expect(find.text('Tất cả (2)'), findsOneWidget);
    expect(find.text('Tiền vào 11/2026'), findsOneWidget);
    expect(find.textContaining('8.000'), findsWidgets);

    await tester.tap(find.byTooltip('Tìm kiếm'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'luong');
    await tester.pumpAndSettle();
    expect(find.text('Tất cả (1)'), findsOneWidget);
    expect(find.text('Sổ tiết kiệm'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'khong co');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xem tất cả'));
    await tester.pumpAndSettle();
    expect(find.text('Tất cả (3)'), findsOneWidget);
    expect(find.text('Mọi tháng'), findsOneWidget);
  });
}
