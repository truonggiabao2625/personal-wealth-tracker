import 'package:finvault_mobile/l10n/l10n.dart';
import 'package:finvault_mobile/shared/widgets/form_helpers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Chọn tiếng Anh thì không còn sót chữ viết tắt tiếng Việt ("tr", "T12").
void main() {
  setUp(() => setAppStrings(const Locale('en')));
  tearDown(() => setAppStrings(const Locale('vi')));

  testWidgets('nút cộng nhanh ghi +1M và vẫn cộng đúng số', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: QuickAmountChips(controller: controller)),
      ),
    );
    expect(find.textContaining('tr'), findsNothing);

    await tester.tap(find.text('+500K'));
    await tester.tap(find.text('+1M'));
    expect(controller.text.replaceAll(RegExp(r'\D'), ''), '1500000');
  });

  test('tên tháng viết tắt', () {
    expect([
      for (var month = 1; month <= 12; month++) t.monthShort('$month'),
    ], 'Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec'.split(' '));
  });
}
