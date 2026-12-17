import 'package:finvault_mobile/core/theme/app_theme.dart';
import 'package:finvault_mobile/core/utils/formatters.dart';
import 'package:finvault_mobile/data/models/asset.dart';
import 'package:finvault_mobile/data/models/asset_transaction.dart';
import 'package:finvault_mobile/data/models/report.dart';
import 'package:finvault_mobile/features/assets/screens/asset_form_screen.dart';
import 'package:finvault_mobile/features/assets/widgets/value_change_sheet.dart';
import 'package:finvault_mobile/features/transactions/screens/transaction_form_screen.dart';
import 'package:finvault_mobile/features/transactions/widgets/transaction_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Sửa giá trị tài sản: app phải hỏi vì sao đổi, để việc sửa số nhập sai hay
/// tiêu bớt tiền không bị tính nhầm thành lãi/lỗ.

final _now = DateTime(2026, 12, 17);

Asset _asset(int value, {String name = 'Vàng SJC'}) => Asset(
  id: 'a1',
  name: name,
  type: AssetType.gold,
  value: value,
  updatedAt: _now,
);

AssetTransaction? _change(int from, int to, ValueChangeReason reason) =>
    transactionForChange(
      before: _asset(from),
      after: _asset(to),
      reason: reason,
      now: _now,
    );

AssetTransaction _transaction(TransactionType type, int amount) =>
    AssetTransaction(
      id: 't1',
      assetId: 'a1',
      assetName: 'Vàng SJC',
      type: type,
      amount: amount,
      date: _now,
    );

/// Màn hình cao để thấy hết form và bảng hỏi.
Future<void> _open(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(411, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(theme: AppTheme.light, home: screen));
  await tester.pumpAndSettle();
}

void main() {
  group('giao dịch ghi lại khi sửa giá trị', () {
    test('giá lên/xuống thì ghi điều chỉnh giá, giữ dấu', () {
      final up = _change(100, 130, ValueChangeReason.price)!;
      expect((up.type, up.amount), (TransactionType.adjust, 30));

      final down = _change(100, 80, ValueChangeReason.price)!;
      expect((down.type, down.amount), (TransactionType.adjust, -20));
    });

    test('nạp/rút thì ghi tiền vào/ra, luôn là số dương', () {
      final moneyIn = _change(100, 130, ValueChangeReason.money)!;
      expect((moneyIn.type, moneyIn.amount), (TransactionType.deposit, 30));

      final moneyOut = _change(100, 80, ValueChangeReason.money)!;
      expect((moneyOut.type, moneyOut.amount), (TransactionType.withdraw, 20));
    });

    test('sửa số nhập sai, hoặc giá trị không đổi, thì không ghi gì', () {
      expect(_change(100, 130, ValueChangeReason.mistake), isNull);
      for (final reason in ValueChangeReason.values) {
        expect(_change(100, 100, reason), isNull);
      }
    });

    test('vừa sửa giá trị vừa đổi tên thì ghi tên mới', () {
      final item = transactionForChange(
        before: _asset(100),
        after: _asset(130, name: 'Nhẫn 9999'),
        reason: ValueChangeReason.price,
        now: _now,
      )!;
      expect(item.assetName, 'Nhẫn 9999');
    });

    test('chỉ giá lên/xuống mới tính vào lãi/lỗ', () {
      // Gõ nhầm 1 triệu, sửa lại thành 10 triệu.
      int profitOf(ValueChangeReason reason) {
        final item = _change(1000000, 10000000, reason);
        return profitByAsset([_asset(10000000)], [?item]).single.profit;
      }

      expect(profitOf(ValueChangeReason.price), 9000000);
      expect(profitOf(ValueChangeReason.money), 0);
      expect(profitOf(ValueChangeReason.mistake), 0);
    });
  });

  group('bảng hỏi vì sao giá trị đổi', () {
    late Future<ValueChangeReason?> answer;

    Future<void> ask(WidgetTester tester, {required int to}) async {
      await _open(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  answer = askValueChangeReason(context, from: 100, to: to),
              child: const Text('hỏi'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('hỏi'));
      await tester.pumpAndSettle();
    }

    testWidgets('giá trị tăng: trả về lý do đã chọn', (tester) async {
      await ask(tester, to: 130);
      expect(
        find.text('Từ ${formatVnd(100)} thành ${formatVnd(130)}'),
        findsOneWidget,
      );
      expect(find.text('Giá lên'), findsOneWidget);

      await tester.tap(find.text('Vừa nạp thêm'));
      await tester.pumpAndSettle();
      expect(await answer, ValueChangeReason.money);
    });

    testWidgets('giá trị giảm: đổi câu chữ theo chiều giảm', (tester) async {
      await ask(tester, to: 80);
      expect(find.text('Giá xuống'), findsOneWidget);
      expect(find.text('Đã rút hoặc tiêu bớt'), findsOneWidget);

      await tester.tap(find.text('Nhập sai, sửa lại'));
      await tester.pumpAndSettle();
      expect(await answer, ValueChangeReason.mistake);
    });

    testWidgets('bấm ra ngoài thì không chọn gì', (tester) async {
      await ask(tester, to: 130);
      await tester.tapAt(const Offset(200, 20));
      await tester.pumpAndSettle();
      expect(await answer, isNull);
    });
  });

  testWidgets('form sửa tài sản: đóng bảng hỏi thì ở lại form', (tester) async {
    await _open(tester, AssetFormScreen(asset: _asset(1000000)));
    await tester.enterText(
      find.widgetWithText(TextField, '1.000.000'),
      '2000000',
    );
    await tester.tap(find.text('Lưu thay đổi'));
    await tester.pumpAndSettle();
    expect(find.text('Vì sao giá trị thay đổi?'), findsOneWidget);

    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();
    expect(find.text('Vì sao giá trị thay đổi?'), findsNothing);
    expect(find.text('Sửa tài sản'), findsOneWidget);
    expect(find.text('2.000.000'), findsOneWidget);
  });

  group('bỏ một lần điều chỉnh khỏi lãi/lỗ', () {
    Future<void> openDetail(WidgetTester tester, AssetTransaction item) async {
      await _open(tester, Scaffold(body: TransactionTile(item: item)));
      await tester.tap(find.byType(TransactionTile));
      await tester.pumpAndSettle();
    }

    testWidgets('điều chỉnh giá có nút, bấm thì hỏi lại', (tester) async {
      await openDetail(tester, _transaction(TransactionType.adjust, 9000000));
      await tester.tap(find.text('Không tính là lãi/lỗ'));
      await tester.pumpAndSettle();
      expect(find.text('Không tính là lãi/lỗ?'), findsOneWidget);
      expect(
        find.textContaining('Chọn khi ${formatSignedVnd(9000000)} này'),
        findsOneWidget,
      );

      await tester.tap(find.text('Hủy'));
      await tester.pumpAndSettle();
      expect(find.text('Không tính là lãi/lỗ?'), findsNothing);
    });

    testWidgets('nạp/rút thì không có nút này', (tester) async {
      await openDetail(tester, _transaction(TransactionType.deposit, 5000));
      expect(find.text('Không tính là lãi/lỗ'), findsNothing);
    });
  });

  group('form nạp/rút', () {
    testWidgets('chưa có tài sản thì mời thêm tài sản', (tester) async {
      await _open(
        tester,
        TransactionFormScreen(assets: Stream.value(const [])),
      );
      expect(find.text('Chưa có tài sản nào'), findsOneWidget);
      expect(find.text('Thêm tài sản'), findsOneWidget);
      expect(find.text('Lưu giao dịch'), findsNothing);
    });

    testWidgets('có tài sản thì hiện form', (tester) async {
      await _open(
        tester,
        TransactionFormScreen(assets: Stream.value([_asset(1000000)])),
      );
      expect(find.text('Chọn tài sản'), findsOneWidget);
      expect(find.text('Lưu giao dịch'), findsOneWidget);
    });
  });
}
