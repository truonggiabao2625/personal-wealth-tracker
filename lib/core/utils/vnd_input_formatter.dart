import 'package:flutter/services.dart';

import 'formatters.dart';

/// Số tiền nhập tối đa 15 chữ số (dưới 1 triệu tỷ đồng).
const maxVndDigits = 15;

/// Tự thêm dấu chấm ngăn hàng nghìn khi gõ số tiền: 1500000 -> 1.500.000.
/// Dùng chung với `parseVnd` để đọc lại giá trị.
class VndInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    // Quá dài (vượt [maxVndDigits] chữ số) thì giữ nguyên số cũ, tránh
    // tràn số làm ô nhập bị xóa trắng.
    if (digits.length > maxVndDigits) return oldValue;
    final value = parseVnd(newValue.text);
    if (value == null) return const TextEditingValue();

    final text = formatThousands(value);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
