import 'package:finvault_mobile/core/theme/app_theme.dart';
import 'package:finvault_mobile/data/models/asset.dart';
import 'package:finvault_mobile/data/models/market.dart';
import 'package:finvault_mobile/data/repositories/firestore_helpers.dart';
import 'package:finvault_mobile/features/assets/widgets/gold_price_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

const _gold = GoldHolding(code: 'SJ9999', chi: 2.5, baseValue: 30000000);

Asset _asset({int value = 30000000, GoldHolding? gold = _gold}) => Asset(
  id: 'a1',
  name: 'Nhẫn',
  type: AssetType.gold,
  value: value,
  updatedAt: DateTime(2026, 12),
  gold: gold,
);

// 132.500.000/lượng -> 2,5 chỉ = 33.125.000.
const _board = GoldBoard(
  items: [
    GoldPrice(code: 'SJ9999', name: 'x', buy: 132500000, sell: 136500000),
  ],
);

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('GoldHolding', () {
    test('ghi rồi đọc lại giữ nguyên', () {
      final back = Asset.fromMap('a1', _asset().toMap()).gold!;
      expect(back.code, 'SJ9999');
      expect(back.chi, 2.5);
      expect(back.baseValue, 30000000);
    });

    test('dữ liệu cũ hoặc sai thì coi như chưa nhập', () {
      expect(GoldHolding.fromMap(null), isNull);
      expect(GoldHolding.fromMap({'code': 'SJ9999'}), isNull);
      expect(GoldHolding.fromMap({'code': '', 'chi': 1}), isNull);
      expect(GoldHolding.fromMap({'code': 'SJ9999', 'chi': 0}), isNull);
    });

    test('copyWith giữ, đổi hoặc bỏ được số lượng', () {
      expect(_asset().copyWith(name: 'B').gold, _gold);
      expect(_asset().copyWith(gold: () => null).gold, isNull);
    });

    test('hiển thị số chỉ', () {
      expect(_gold.label, '2,5 chỉ · Nhẫn SJC 9999');
      expect(
        const GoldHolding(code: 'PQHNVM', chi: 10, baseValue: 0).label,
        '10 chỉ · PNJ',
      );
    });
  });

  group('GoldPriceCard', () {
    GoldHolding? saved;

    Future<void> show(
      WidgetTester tester,
      Asset asset, {
      Future<GoldBoard> Function({bool force})? load,
    }) async {
      saved = null;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: GoldPriceCard(
              asset: asset,
              loadBoard: load ?? ({force = false}) async => _board,
              onSave: (gold) async {
                saved = gold;
                return true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('bấm một nút để lưu giá trị theo giá hôm nay', (tester) async {
      await show(tester, _asset());
      expect(find.textContaining('33.125.000'), findsOneWidget);
      expect(find.textContaining('+3.125.000'), findsOneWidget);
      await tester.tap(find.text('Cập nhật theo giá hôm nay'));
      await tester.pump();
      expect(saved!.baseValue, 33125000);
      expect(saved!.chi, 2.5);
    });

    testWidgets('đã đúng giá thì không có nút cập nhật', (tester) async {
      await show(
        tester,
        _asset(value: 33125000, gold: _gold.withBaseValue(33125000)),
      );
      expect(find.text('Đã đúng theo giá hôm nay.'), findsOneWidget);
      expect(find.byType(OutlinedButton), findsNothing);
    });

    testWidgets('đã nạp/rút thì bắt nhập lại, không ghi đè', (tester) async {
      await show(tester, _asset(value: 45000000));
      expect(find.text('Cập nhật theo giá hôm nay'), findsNothing);
      expect(find.text('Nhập lại số lượng'), findsOneWidget);
    });

    testWidgets('chưa nhập số lượng thì mời nhập', (tester) async {
      await show(tester, _asset(gold: null));
      expect(find.text('Nhập số lượng vàng'), findsOneWidget);
    });

    testWidgets('lỗi mạng thì thử lại được', (tester) async {
      await show(
        tester,
        _asset(),
        load: ({force = false}) async =>
            force ? _board : throw const DataFailure('Mất mạng'),
      );
      expect(find.text('Mất mạng'), findsOneWidget);
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.textContaining('33.125.000'), findsOneWidget);
    });
  });
}
