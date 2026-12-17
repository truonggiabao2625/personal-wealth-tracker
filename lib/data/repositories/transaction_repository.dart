import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/asset_transaction.dart';
import 'firestore_helpers.dart';
import 'net_worth_repository.dart';

/// Đọc/ghi giao dịch tại `users/{uid}/transactions` (TV2).
///
/// Mỗi thao tác ghi hai nơi: giao dịch và giá trị tài sản. Cả hai nằm trong
/// một batch nên hoặc cùng thành công, hoặc không thay đổi gì; nhờ vậy giá
/// trị tài sản luôn khớp với lịch sử.
class TransactionRepository {
  CollectionReference<Map<String, dynamic>> get _transactions =>
      currentUserDoc().collection('transactions');

  /// Toàn bộ giao dịch, mới nhất lên đầu, tự cập nhật khi có thay đổi.
  Stream<List<AssetTransaction>> watchAll() => watchList(
    _transactions.orderBy('date', descending: true),
    AssetTransaction.fromMap,
  );

  /// Thêm giao dịch nạp/rút và cộng/trừ vào giá trị tài sản.
  Future<bool> add(AssetTransaction item) {
    final batch = FirebaseFirestore.instance.batch();
    batch.set(_transactions.doc(), item.toMap());
    _changeAssetValue(batch, item.assetId, item.signedAmount);
    return commitAndRecordNetWorth(batch);
  }

  /// Sửa giao dịch đã có (cùng tài sản). Giá trị tài sản được bù phần
  /// chênh lệch giữa số tiền cũ và mới.
  Future<bool> update({
    required AssetTransaction before,
    required AssetTransaction after,
  }) {
    final batch = FirebaseFirestore.instance.batch();
    batch.update(_transactions.doc(before.id), after.toMap());
    _changeAssetValue(
      batch,
      before.assetId,
      after.signedAmount - before.signedAmount,
    );
    return commitAndRecordNetWorth(batch);
  }

  /// Xóa giao dịch và hoàn lại giá trị tài sản như trước khi có giao dịch.
  Future<bool> delete(AssetTransaction item) {
    final batch = FirebaseFirestore.instance.batch();
    batch.delete(_transactions.doc(item.id));
    _changeAssetValue(batch, item.assetId, -item.signedAmount);
    return commitAndRecordNetWorth(batch);
  }

  /// Xóa một lần "Điều chỉnh giá" vì thật ra chỉ là sửa số nhập sai.
  /// Giá trị tài sản giữ nguyên, chỉ là không còn tính vào lãi/lỗ.
  Future<bool> deleteAdjustment(AssetTransaction item) =>
      runWrite(_transactions.doc(item.id).delete);

  /// Cộng [amount] (có thể âm) vào giá trị tài sản. Dùng `increment` để máy
  /// chủ tự cộng, không bị sai khi hai máy cùng sửa một lúc.
  void _changeAssetValue(WriteBatch batch, String assetId, int amount) {
    batch.update(currentUserDoc().collection('assets').doc(assetId), {
      'value': FieldValue.increment(amount),
      'updatedAt': DateTime.now(),
    });
  }
}

final transactionRepository = TransactionRepository();
