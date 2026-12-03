import 'package:flutter/services.dart';

import 'formatters.dart';

/// Tự thêm dấu chấm ngăn hàng nghìn khi gõ số tiền: 1500000 -> 1.500.000.
/// Dùng chung với `parseVnd` để đọc lại giá trị.
class VndInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final value = parseVnd(newValue.text);
    if (value == null) return const TextEditingValue();

    final text = formatThousands(value);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
