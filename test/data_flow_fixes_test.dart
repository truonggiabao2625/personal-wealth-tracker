import 'dart:async';

import 'package:finvault_mobile/core/theme/app_theme.dart';
import 'package:finvault_mobile/data/models/asset.dart';
import 'package:finvault_mobile/data/models/asset_transaction.dart';
import 'package:finvault_mobile/data/models/goal.dart';
import 'package:finvault_mobile/data/repositories/firestore_helpers.dart';
import 'package:finvault_mobile/features/assets/screens/asset_detail_screen.dart';
import 'package:finvault_mobile/shared/widgets/form_helpers.dart';
import 'package:finvault_mobile/shared/widgets/live_data_mixin.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

Asset _asset({String id = 'a1', int value = 1000}) => Asset(
  id: id,
  name: 'Vàng',
  type: AssetType.gold,
  value: value,
  updatedAt: DateTime(2026, 12),
  note: '',
);

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('Xóa tài sản thì đóng màn chi tiết', () {
    late StreamController<List<Asset>> assets;
    late GoRouter router;

    Future<void> open(WidgetTester tester) async {
      assets = StreamController<List<Asset>>();
      addTearDown(assets.close);
      router = GoRouter(
        initialLocation: '/ds',
        routes: [
          GoRoute(
            path: '/ds',
            builder: (_, _) => const Scaffold(body: Text('DANH SACH')),
            routes: [
              GoRoute(
                path: 'chi-tiet',
                builder: (_, _) => AssetDetailScreen(
                  initial: _asset(),
                  assets: assets.stream,
                  transactions: Stream.value(const <AssetTransaction>[]),
                ),
              ),
              GoRoute(
                path: 'sua',
                builder: (_, _) => const Scaffold(body: Text('MAN SUA')),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      );
      router.push('/ds/chi-tiet');
      assets.add([_asset()]);
      await tester.pumpAndSettle();
      expect(find.byType(AssetDetailScreen), findsOneWidget);
    }

    testWidgets('xóa từ màn sửa: không đóng nhầm màn sửa', (tester) async {
      await open(tester);
      router.push('/ds/sua');
      await tester.pumpAndSettle();

      // Danh sách đổi ngay, trước khi màn sửa lưu xong và tự đóng.
      assets.add(const []);
      await tester.pumpAndSettle();
      expect(find.text('MAN SUA'), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('DANH SACH'), findsOneWidget);
      expect(find.byType(AssetDetailScreen, skipOffstage: false), findsNothing);
    });

    testWidgets('bị xóa ở máy khác lúc đang xem', (tester) async {
      await open(tester);
      assets.add(const []);
      await tester.pumpAndSettle();
      expect(find.text('DANH SACH'), findsOneWidget);
    });
  });

  test('goalLinkToSave chỉ bỏ liên kết khi chắc chắn tài sản không còn', () {
    expect(goalLinkToSave('a1', null), 'a1');
    expect(goalLinkToSave('a1', [_asset()]), 'a1');
    expect(goalLinkToSave('a1', [_asset(id: 'a2')]), isNull);
    expect(goalLinkToSave('a1', const []), isNull);
    expect(goalLinkToSave(null, [_asset()]), isNull);
  });

  test('savedFromAsset không âm', () {
    expect(savedFromAsset(_asset(value: 500)), 500);
    expect(savedFromAsset(_asset(value: -5)), 0);
  });

  test('runWrite cho biết máy chủ đã nhận hay còn chờ mạng', () async {
    expect(await runWrite(() async {}), isTrue);
    expect(
      await runWrite(
        () => Completer<void>().future,
        timeout: const Duration(milliseconds: 5),
      ),
      isFalse,
    );
  });

  testWidgets('showSaved báo sẽ đồng bộ khi chưa có mạng', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showSaved(context, 'Đã lưu', synced: false),
              child: const Text('LUU'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('LUU'));
    await tester.pump();
    expect(find.text('Đã lưu. Sẽ đồng bộ khi có mạng.'), findsOneWidget);
  });

  testWidgets('dữ liệu lỗi thì bấm Thử lại để tải lại', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: _NumberView(
            create: () =>
                ++calls == 1 ? Stream<int>.error('mất mạng') : Stream.value(42),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text('so 42'), findsOneWidget);
    expect(calls, 2);
  });

  testWidgets('kéo làm mới thì đăng ký lại, vẫn giữ dữ liệu cũ', (
    tester,
  ) async {
    var calls = 0;
    final pending = StreamController<int>();
    addTearDown(pending.close);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: _NumberView(
            create: () => ++calls == 1 ? Stream.value(1) : pending.stream,
          ),
        ),
      ),
    );
    await tester.pump();
    final state = tester.state<_NumberViewState>(find.byType(_NumberView));
    final done = state.refresh();
    await tester.pump(const Duration(milliseconds: 400));
    await done;
    expect(calls, 2);
    expect(find.text('so 1'), findsOneWidget);

    pending.add(2);
    await tester.pumpAndSettle();
    expect(find.text('so 2'), findsOneWidget);
  });

  testWidgets('nguồn phụ bị lỗi thì không chặn màn hình', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: _NumberView(
            create: () => Stream.value(7),
            extra: () => Stream<int>.error('lỗi phụ'),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('so 7'), findsOneWidget);
  });
}

/// Màn hình nhỏ nhất dùng [LiveDataMixin].
class _NumberView extends StatefulWidget {
  const _NumberView({required this.create, this.extra});

  final Stream<int> Function() create;
  final Stream<int> Function()? extra;

  @override
  State<_NumberView> createState() => _NumberViewState();
}

class _NumberViewState extends State<_NumberView> with LiveDataMixin {
  int? _number;

  @override
  void listenToData() {
    listen(widget.create(), (data) => _number = data);
    if (widget.extra case final extra?) {
      listen(extra(), (_) {}, onError: () {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loadFailed || _number == null) return loadingOrError();
    return Text('so $_number');
  }
}
