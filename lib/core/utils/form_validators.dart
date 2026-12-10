import 'formatters.dart';
import '../../l10n/l10n.dart';

// Hàm kiểm tra ô nhập dùng chung cho các form (tài sản, giao dịch, mục tiêu).
// Mỗi hàm trả câu báo lỗi, hoặc null nếu hợp lệ.

/// Ô bắt buộc nhập. [field] là tên ô, vd. "tên tài sản".
String? validateRequired(String? value, String field) {
  if (value == null || value.trim().isEmpty) return t.pleaseEnter(field);
  return null;
}

/// Số tiền phải lớn hơn 0. Chấp nhận "1.500.000" hoặc "1500000".
String? validateAmount(String? value) {
  final amount = parseVnd(value ?? '');
  if (amount == null) return t.pleaseEnterAmount;
  if (amount <= 0) return t.amountMustBePositive;
  return null;
}

/// Số tiền được phép bằng 0 (vd. số đã tích lũy của mục tiêu mới).
String? validateAmountOrZero(String? value) {
  if (parseVnd(value ?? '') == null) return t.pleaseEnterAmount;
  return null;
}
