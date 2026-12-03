import 'package:finvault_mobile/core/utils/form_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('validateRequired', () {
    expect(validateRequired(null, 'tên'), 'Vui lòng nhập tên');
    expect(validateRequired('  ', 'tên'), 'Vui lòng nhập tên');
    expect(validateRequired('Vàng', 'tên'), isNull);
  });

  test('validateAmount', () {
    expect(validateAmount(''), 'Vui lòng nhập số tiền');
    expect(validateAmount(null), 'Vui lòng nhập số tiền');
    expect(validateAmount('0'), 'Số tiền phải lớn hơn 0');
    expect(validateAmount('1.500.000'), isNull);
  });

  test('validateAmountOrZero', () {
    expect(validateAmountOrZero(''), 'Vui lòng nhập số tiền');
    expect(validateAmountOrZero('0'), isNull);
  });
}
