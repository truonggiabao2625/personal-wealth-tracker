/// Loại giao dịch trên một tài sản.
enum TransactionType {
  deposit('Nạp thêm'),
  withdraw('Rút ra');

  const TransactionType(this.label);

  final String label;
}

/// Một lần nạp thêm hoặc rút ra khỏi tài sản (TV2 – ghi số CN theo đề).
/// Đặt tên AssetTransaction để không trùng `Transaction` của Firestore.
class AssetTransaction {
  const AssetTransaction({
    required this.id,
    required this.assetName,
    required this.type,
    required this.amount,
    required this.date,
    this.note = '',
  });

  final String id;
  final String assetName;
  final TransactionType type;

  /// Số tiền luôn dương; chiều tăng/giảm xem ở [type].
  final int amount;
  final DateTime date;
  final String note;

  /// Số tiền có dấu: nạp là dương, rút là âm.
  int get signedAmount =>
      type == TransactionType.deposit ? amount : -amount;
}

/// Tổng tiền vào trừ tiền ra trong cùng tháng với [now].
int netFlowInMonth(List<AssetTransaction> items, DateTime now) {
  var sum = 0;
  for (final item in items) {
    if (item.date.year == now.year && item.date.month == now.month) {
      sum += item.signedAmount;
    }
  }
  return sum;
}
