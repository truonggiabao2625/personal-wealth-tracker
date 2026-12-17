import 'package:intl/intl.dart';

import '../../l10n/l10n.dart';

final _vnd = NumberFormat.currency(
  locale: 'vi_VN',
  symbol: '₫',
  decimalDigits: 0,
);

final _thousands = NumberFormat.decimalPattern('vi_VN');
final _date = DateFormat('dd/MM/yyyy');
final _shortDate = DateFormat('dd/MM');

/// Định dạng tiền Việt: 1500000 -> "1.500.000 ₫".
/// Mọi màn hình hiển thị tiền đều dùng hàm này để thống nhất.
String formatVnd(num amount) => _vnd.format(amount);

/// Số có dấu chấm ngăn hàng nghìn, không kèm ký hiệu: 1500000 -> "1.500.000".
/// Dùng cho ô nhập số tiền.
String formatThousands(int value) => _thousands.format(value);

/// Đọc số tiền người dùng nhập ("1.500.000", "1500000 ₫"...) thành số nguyên.
/// Bỏ mọi ký tự không phải chữ số; trả null nếu không có chữ số nào.
int? parseVnd(String text) {
  final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return null;
  return int.tryParse(digits);
}

/// Tiền có dấu: +1.000 ₫, -1.000 ₫, 0 ₫. Dùng cho lãi/lỗ, tăng/giảm.
String formatSignedVnd(int amount) =>
    amount > 0 ? '+${formatVnd(amount)}' : formatVnd(amount);

/// Tỷ lệ có dấu, một chữ số thập phân: 0.125 -> "+12,5%".
String formatSignedPercent(double rate) {
  final text = (rate * 100).abs().toStringAsFixed(1).replaceAll('.', ',');
  if (rate > 0) return '+$text%';
  if (rate < 0) return '-$text%';
  return '$text%';
}

/// Lãi/lỗ kèm tỷ lệ: "+1.500.000 ₫ (+15,0%)". Không có tỷ lệ thì chỉ hiện tiền.
String formatProfit(int profit, double? rate) {
  if (rate == null) return formatSignedVnd(profit);
  return '${formatSignedVnd(profit)} (${formatSignedPercent(rate)})';
}

/// Ngày dạng 27/11/2026.
String formatDate(DateTime date) => _date.format(date);

/// Ngày tương đối cho danh sách: "Hôm nay", "Hôm qua", hoặc ngày/tháng.
/// Chỉ ghi năm khi khác năm nay, để dòng chữ ngắn và không bị cắt.
String formatRelativeDate(DateTime date, DateTime now) {
  final day = DateTime(date.year, date.month, date.day);
  final today = DateTime(now.year, now.month, now.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return t.today;
  if (diff == 1) return t.yesterday;
  return date.year == now.year ? _shortDate.format(date) : formatDate(date);
}
