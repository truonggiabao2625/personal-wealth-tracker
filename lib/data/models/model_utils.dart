import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;

// Hàm phụ để đọc dữ liệu Firestore thành kiểu Dart một cách an toàn:
// thiếu trường hoặc sai kiểu thì dùng giá trị mặc định thay vì làm app lỗi.

/// Đọc ngày: Firestore trả `Timestamp`; dữ liệu viết từ app là `DateTime`.
DateTime readDate(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return DateTime.fromMillisecondsSinceEpoch(0);
}

/// Như [readDate] nhưng cho phép không có ngày.
DateTime? readOptionalDate(Object? value) {
  if (value == null) return null;
  return readDate(value);
}

/// Đọc số tiền (đồng). Firestore có thể trả `int` hoặc `double`.
int readInt(Object? value) => value is num ? value.toInt() : 0;

/// Bỏ phần giờ, chỉ giữ ngày.
DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

/// Hai thời điểm có cùng tháng của cùng năm không.
bool isSameMonth(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month;

String readString(Object? value) => value is String ? value : '';
