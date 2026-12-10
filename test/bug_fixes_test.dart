import 'package:finvault_mobile/core/utils/form_validators.dart';
import 'package:finvault_mobile/core/utils/vnd_input_formatter.dart';
import 'package:finvault_mobile/data/models/goal.dart';
import 'package:finvault_mobile/shared/widgets/form_helpers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Goal.isOverdue', () {
    final now = DateTime(2026, 12, 10, 15);

    test('hạn đã qua và chưa đủ tiền là quá hạn', () {
      final g = Goal(
        id: '1',
        name: 'Xe',
        target: 100,
        saved: 10,
        deadline: DateTime(2026, 12, 9),
      );
      expect(g.isOverdue(now), isTrue);
    });

    test('hạn là hôm nay, không có hạn, hoặc đã đủ tiền thì không', () {
      expect(
        Goal(
          id: '1',
          name: 'Xe',
          target: 100,
          saved: 10,
          deadline: DateTime(2026, 12, 10),
        ).isOverdue(now),
        isFalse,
      );
      expect(
        const Goal(id: '1', name: 'Xe', target: 100, saved: 10).isOverdue(now),
        isFalse,
      );
      expect(
        Goal(
          id: '1',
          name: 'Xe',
          target: 100,
          saved: 100,
          deadline: DateTime(2026, 1, 1),
        ).isOverdue(now),
        isFalse,
      );
    });
  });

  group('VndInputFormatter', () {
    final f = VndInputFormatter();
    TextEditingValue v(String t) => TextEditingValue(text: t);

    test('thêm dấu chấm hàng nghìn', () {
      expect(f.formatEditUpdate(v(''), v('1500000')).text, '1.500.000');
    });

    test('quá 15 chữ số thì giữ số cũ, không xóa trắng ô', () {
      final old = v('999.999.999.999.999');
      expect(f.formatEditUpdate(old, v('9999999999999999')), old);
      expect(
        f.formatEditUpdate(old, v('99999999999999999999999')),
        old,
      );
    });
  });

  test('giá trị tài sản được phép bằng 0', () {
    expect(validateAmountOrZero('0'), isNull);
    expect(validateAmountOrZero(''), isNotNull);
  });

  testWidgets('pickDate không lỗi khi ngày đang chọn nằm ngoài khoảng', (
    tester,
  ) async {
    final now = DateTime.now();
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => pickDate(
              context,
              // Hạn chót đã qua, giống mục tiêu quá hạn.
              initial: DateTime(now.year - 1, 1, 1),
              first: now,
              last: DateTime(now.year + 50),
            ),
            child: const Text('mở'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Chọn ngày'), findsOneWidget);
  });
}
