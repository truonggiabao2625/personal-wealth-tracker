import 'package:intl/intl.dart';

import 'asset.dart';
import 'asset_transaction.dart';
import 'goal.dart';

final _date = DateFormat('dd/MM/yyyy');
final _dateTime = DateFormat('dd/MM/yyyy HH:mm');

/// Một ô CSV: bọc ngoặc kép nếu có dấu phẩy, ngoặc kép hoặc xuống dòng.
String csvCell(Object? value) {
  final text = value?.toString() ?? '';
  if (text.contains(RegExp(r'[",\r\n]'))) {
    return '"${text.replaceAll('"', '""')}"';
  }
  return text;
}

/// Ghép các dòng thành CSV. Thêm BOM để Excel đọc đúng tiếng Việt.
String toCsv(List<List<Object?>> rows) {
  final body = rows.map((r) => r.map(csvCell).join(',')).join('\r\n');
  return '﻿$body\r\n';
}

/// CSV danh sách tài sản. Số tiền ghi dạng số nguyên (đồng) để
/// bảng tính tính toán được.
String assetsCsv(List<Asset> assets) => toCsv([
  ['Tên', 'Loại', 'Giá trị (đồng)', 'Cập nhật', 'Ghi chú'],
  for (final a in assets)
    [a.name, a.type.label, a.value, _dateTime.format(a.updatedAt), a.note],
]);

/// CSV giao dịch, mới nhất lên đầu. Cột "Có dấu": nạp dương, rút âm.
String transactionsCsv(List<AssetTransaction> transactions) {
  final sorted = [...transactions]..sort((a, b) => b.date.compareTo(a.date));
  return toCsv([
    ['Ngày', 'Tài sản', 'Loại', 'Số tiền (đồng)', 'Có dấu (đồng)', 'Ghi chú'],
    for (final t in sorted)
      [
        _date.format(t.date),
        t.assetName,
        t.type.label,
        t.amount.abs(),
        t.signedAmount,
        t.note,
      ],
  ]);
}

/// CSV mục tiêu.
String goalsCsv(List<Goal> goals) => toCsv([
  ['Tên', 'Cần (đồng)', 'Đã có (đồng)', 'Tiến độ (%)', 'Hạn'],
  for (final g in goals)
    [
      g.name,
      g.target,
      g.saved,
      g.target <= 0 ? 0 : (g.saved * 100 / g.target).round(),
      g.deadline == null ? '' : _date.format(g.deadline!),
    ],
]);
