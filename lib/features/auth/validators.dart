import '../../l10n/l10n.dart';

// Các hàm kiểm tra ô nhập cho form tài khoản.
// Mỗi hàm trả về câu báo lỗi, hoặc null nếu hợp lệ.

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? validateName(String? value) {
  if (value == null || value.trim().isEmpty) return t.pleaseEnterName;
  return null;
}

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return t.pleaseEnterEmail;
  if (!_emailPattern.hasMatch(email)) return t.emailInvalid;
  return null;
}

String? validatePassword(String? value) {
  if (value == null || value.isEmpty) return t.pleaseEnterPassword;
  if (value.length < 6) return t.passwordTooShort;
  return null;
}

String? validateConfirmPassword(String? value, String password) {
  if (value == null || value.isEmpty) return t.pleaseRepeatPassword;
  if (value != password) return t.passwordMismatch;
  return null;
}
