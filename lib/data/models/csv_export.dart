import 'package:intl/intl.dart';

import 'asset.dart';
import 'asset_transaction.dart';
import 'goal.dart';
import '../../l10n/l10n.dart';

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
  [t.csvName, t.csvType, t.csvValue, t.csvUpdated, t.csvNote],
  for (final a in assets)
    [a.name, a.type.label, a.value, _dateTime.format(a.updatedAt), a.note],
]);

/// CSV giao dịch, mới nhất lên đầu. Cột "Có dấu": nạp dương, rút âm.
String transactionsCsv(List<AssetTransaction> transactions) {
  final sorted = [...transactions]..sort((a, b) => b.date.compareTo(a.date));
  return toCsv([
    [
      t.csvDate,
      t.csvAsset,
      t.csvType,
      t.csvAmount,
      t.csvSigned,
      t.csvNote,
    ],
    for (final tx in sorted)
      [
        _date.format(tx.date),
        tx.assetName,
        tx.type.label,
        tx.amount.abs(),
        tx.signedAmount,
        displayNote(tx),
      ],
  ]);
}

/// CSV mục tiêu.
String goalsCsv(List<Goal> goals) => toCsv([
  [t.csvName, t.csvTarget, t.csvSaved, t.csvProgress, t.csvDeadline],
  for (final g in goals)
    [
      g.name,
      g.target,
      g.saved,
      g.target <= 0 ? 0 : (g.saved * 100 / g.target).round(),
      g.deadline == null ? '' : _date.format(g.deadline!),
    ],
]);
