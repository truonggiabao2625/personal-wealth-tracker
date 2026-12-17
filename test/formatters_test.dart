import 'package:finvault_mobile/core/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatVnd', () {
    test('có dấu chấm phân cách hàng nghìn và ký hiệu ₫', () {
      final text = formatVnd(1500000);
      expect(text, contains('1.500.000'));
      expect(text, contains('₫'));
    });
    test('số 0', () {
      expect(formatVnd(0), contains('0'));
    });
    test('làm tròn, không có phần thập phân', () {
      expect(formatVnd(1234.6), contains('1.235'));
    });
  });

  test('formatThousands', () {
    expect(formatThousands(1500000), '1.500.000');
    expect(formatThousands(0), '0');
  });

  group('parseVnd', () {
    test('đọc được số có dấu chấm hoặc ký hiệu', () {
      expect(parseVnd('1.500.000'), 1500000);
      expect(parseVnd('1500000 ₫'), 1500000);
    });
    test('không có chữ số thì trả null', () {
      expect(parseVnd(''), isNull);
      expect(parseVnd('abc'), isNull);
    });
  });

  group('ngày', () {
    final now = DateTime(2026, 11, 27, 9);

    test('formatDate', () {
      expect(formatDate(DateTime(2026, 3, 5)), '05/03/2026');
    });
    test('formatRelativeDate', () {
      expect(formatRelativeDate(DateTime(2026, 11, 27, 23), now), 'Hôm nay');
      expect(formatRelativeDate(DateTime(2026, 11, 26, 1), now), 'Hôm qua');
      expect(formatRelativeDate(DateTime(2026, 11, 20), now), '20/11');
      expect(formatRelativeDate(DateTime(2025, 11, 20), now), '20/11/2025');
    });
  });

  test('formatSignedVnd và formatSignedPercent có dấu', () {
    String clean(String v) => v.replaceAll('\u00A0', ' ');
    expect(clean(formatSignedVnd(1500000)), '+1.500.000 ₫');
    expect(clean(formatSignedVnd(-500000)), '-500.000 ₫');
    expect(clean(formatSignedVnd(0)), '0 ₫');
    expect(formatSignedPercent(0.125), '+12,5%');
    expect(formatSignedPercent(-0.0833), '-8,3%');
    expect(formatSignedPercent(0), '0,0%');
  });
}
