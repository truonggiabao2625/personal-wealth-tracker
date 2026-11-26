// Các hàm kiểm tra ô nhập cho form tài khoản (CN1, CN2, CN3).
// Mỗi hàm trả về câu báo lỗi, hoặc null nếu hợp lệ.

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? validateName(String? value) {
  if (value == null || value.trim().isEmpty) return 'Vui lòng nhập họ tên';
  return null;
}

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Vui lòng nhập email';
  if (!_emailPattern.hasMatch(email)) return 'Email không hợp lệ';
  return null;
}

String? validatePassword(String? value) {
  if (value == null || value.isEmpty) return 'Vui lòng nhập mật khẩu';
  if (value.length < 6) return 'Mật khẩu phải có ít nhất 6 ký tự';
  return null;
}

String? validateConfirmPassword(String? value, String password) {
  if (value == null || value.isEmpty) return 'Vui lòng nhập lại mật khẩu';
  if (value != password) return 'Mật khẩu nhập lại không khớp';
  return null;
}
