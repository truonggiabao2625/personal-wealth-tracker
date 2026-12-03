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
}
