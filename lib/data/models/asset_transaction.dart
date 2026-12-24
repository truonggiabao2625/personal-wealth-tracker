import '../../core/utils/search_text.dart';
import 'asset.dart';
import 'model_utils.dart';
import '../../l10n/l10n.dart';

/// Loại giao dịch trên một tài sản.
enum TransactionType {
  /// Tiền mới bỏ vào tài sản.
  deposit,

  /// Tiền lấy ra khỏi tài sản.
  withdraw,

  /// Giá trị đổi do thị trường (vàng, cổ phiếu lên/xuống, lãi tiết kiệm),
  /// không phải tiền vào/ra. Đây là phần tính vào lãi/lỗ.
  adjust;

  String get label => switch (this) {
    TransactionType.deposit => t.txDeposit,
    TransactionType.withdraw => t.txWithdraw,
    TransactionType.adjust => t.txAdjust,
  };
}

/// Một thay đổi trên tài sản: nạp thêm, rút ra hoặc điều chỉnh giá
/// (TV2).
/// Đặt tên AssetTransaction để không trùng `Transaction` của Firestore.
class AssetTransaction {
  const AssetTransaction({
    required this.id,
    required this.assetId,
    required this.assetName,
    required this.type,
    required this.amount,
    required this.date,
    this.note = '',
  });

  final String id;
  final String assetId;

  /// Tên tài sản, chép sẵn để hiển thị mà không phải đọc lại tài sản.
  /// Đổi tên tài sản thì tên này cũng được đổi theo.
  final String assetName;
  final TransactionType type;

  /// Nạp/rút: luôn dương, chiều xem ở [type].
  /// Điều chỉnh giá: có dấu (âm là giá giảm).
  final int amount;
  final DateTime date;
  final String note;

  /// Số tiền có dấu: nạp là dương, rút là âm, điều chỉnh giữ nguyên dấu.
  int get signedAmount => type == TransactionType.withdraw ? -amount : amount;

  /// true nếu là tiền thật vào/ra (nạp hoặc rút), false nếu chỉ đổi giá.
  bool get isCashFlow => type != TransactionType.adjust;

  /// Đọc từ document `users/{uid}/transactions/{id}`.
  factory AssetTransaction.fromMap(String id, Map<String, dynamic> map) {
    return AssetTransaction(
      id: id,
      assetId: readString(map['assetId']),
      assetName: readString(map['assetName']),
      type:
          TransactionType.values.asNameMap()[map['type']] ??
          TransactionType.deposit,
      amount: readInt(map['amount']),
      date: readDate(map['date']),
      note: readString(map['note']),
    );
  }

  /// Dữ liệu ghi lên Firestore (không gồm [id]).
  Map<String, dynamic> toMap() {
    return {
      'assetId': assetId,
      'assetName': assetName,
      'type': type.name,
      'amount': amount,
      'date': date,
      'note': note,
    };
  }
}

/// Vì sao giá trị tài sản đổi khi sửa trong form. App hỏi người dùng, vì chỉ
/// nhìn số thì không biết là giá lên, nạp thêm hay chỉ sửa số nhập sai.
enum ValueChangeReason {
  /// Giá lên/xuống: tính vào lãi/lỗ.
  price,

  /// Đã nạp thêm hoặc rút bớt: tính là tiền vào/ra.
  money,

  /// Nhập sai nên sửa lại: không ghi gì vào lịch sử.
  mistake,
}

/// Giao dịch cần ghi khi sửa tài sản từ [before] sang [after] vì [reason].
/// Trả về null khi không cần ghi: giá trị không đổi, hoặc chỉ sửa số nhập sai.
AssetTransaction? transactionForChange({
  required Asset before,
  required Asset after,
  required ValueChangeReason reason,
  required DateTime now,
}) {
  final change = after.value - before.value;
  if (change == 0 || reason == ValueChangeReason.mistake) return null;

  final TransactionType type;
  if (reason == ValueChangeReason.price) {
    type = TransactionType.adjust;
  } else {
    type = change > 0 ? TransactionType.deposit : TransactionType.withdraw;
  }
  return AssetTransaction(
    id: '',
    assetId: before.id,
    assetName: after.name,
    type: type,
    // Điều chỉnh giá giữ dấu; nạp/rút luôn ghi số dương.
    amount: type == TransactionType.adjust ? change : change.abs(),
    date: now,
  );
}

/// Ghi chú tự tạo khi sửa giá trị tài sản ở các bản cũ (lưu sẵn chữ
/// tiếng Việt trên Firestore).
const legacyAdjustNote = 'Cập nhật giá trị';

/// Ghi chú để hiển thị: giao dịch điều chỉnh giá tự tạo thì hiện
/// "Cập nhật giá trị" theo ngôn ngữ đang dùng, dù dữ liệu cũ lưu tiếng Việt.
String displayNote(AssetTransaction item) {
  if (item.type == TransactionType.adjust &&
      (item.note.isEmpty || item.note == legacyAdjustNote)) {
    return t.adjustNote;
  }
  return item.note;
}

/// Lọc giao dịch theo từ khóa (tên tài sản, ghi chú; không phân biệt hoa
/// thường và dấu) và theo tháng. Bỏ trống điều kiện nào thì không lọc theo đó.
List<AssetTransaction> filterTransactions(
  List<AssetTransaction> items, {
  String query = '',
  DateTime? month,
}) {
  final key = searchKey(query);
  return items.where((item) {
    if (month != null && !isSameMonth(item.date, month)) return false;
    return searchKey(item.assetName).contains(key) ||
        searchKey(displayNote(item)).contains(key);
  }).toList();
}

/// Các tháng có giao dịch (ngày 1 của tháng), mới nhất lên đầu.
List<DateTime> transactionMonths(List<AssetTransaction> items) {
  final months = {
    for (final item in items) DateTime(item.date.year, item.date.month),
  };
  return months.toList()..sort((a, b) => b.compareTo(a));
}

/// Tổng số tiền của các giao dịch loại [type].
int sumOfType(List<AssetTransaction> items, TransactionType type) {
  var sum = 0;
  for (final item in items) {
    if (item.type == type) sum += item.amount;
  }
  return sum;
}

/// Tiền vào trừ tiền ra trong cùng tháng với [now].
/// Không tính điều chỉnh giá, vì đó không phải tiền thật vào/ra.
int netFlowInMonth(List<AssetTransaction> items, DateTime now) {
  final inMonth = filterTransactions(items, month: now);
  return sumOfType(inMonth, TransactionType.deposit) -
      sumOfType(inMonth, TransactionType.withdraw);
}

/// Giá trị tài sản sau khi bỏ giao dịch [before] và áp giao dịch [after].
/// - Thêm mới: chỉ có [after].
/// - Sửa: có cả hai.
/// - Xóa: chỉ có [before].
/// Kết quả âm nghĩa là thao tác không hợp lệ (rút nhiều hơn số đang có).
int assetValueAfter(
  int currentValue, {
  AssetTransaction? before,
  AssetTransaction? after,
}) {
  return currentValue -
      (before?.signedAmount ?? 0) +
      (after?.signedAmount ?? 0);
}
