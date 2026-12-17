import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/asset_transaction.dart';
import 'firestore_helpers.dart';
import 'net_worth_repository.dart';

/// Đọc/ghi giao dịch tại `users/{uid}/transactions` (TV2).
class TransactionRepository {
  DocumentReference<Map<String, dynamic>> get _user => currentUserDoc();

  /// Toàn bộ giao dịch, mới nhất lên đầu, tự cập nhật khi có thay đổi.
  Stream<List<AssetTransaction>> watchAll() {
    return _user
        .collection('transactions')
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snap) => [
            for (final doc in snap.docs)
              AssetTransaction.fromMap(doc.id, doc.data()),
          ],
        );
  }

  /// Thêm giao dịch nạp/rút và cộng/trừ vào giá trị tài sản.
  /// Hai thao tác ghi cùng một batch: hoặc cả hai thành công, hoặc không
  /// thao tác nào, nên giá trị tài sản luôn khớp với lịch sử.
  Future<bool> add(AssetTransaction item) async {
    final user = _user;
    final batch = FirebaseFirestore.instance.batch();
    batch.set(user.collection('transactions').doc(), item.toMap());
    batch.update(user.collection('assets').doc(item.assetId), {
      'value': FieldValue.increment(item.signedAmount),
      'updatedAt': DateTime.now(),
    });

    final synced = await runWrite(batch.commit);
    netWorthRepository.recordToday().ignore();
    return synced;
  }

  /// Sửa giao dịch đã có (cùng tài sản). Giá trị tài sản được bù phần
  /// chênh lệch giữa số tiền cũ và mới, trong cùng một batch.
  Future<bool> update({
    required AssetTransaction before,
    required AssetTransaction after,
  }) async {
    final user = _user;
    final batch = FirebaseFirestore.instance.batch();
    batch.update(user.collection('transactions').doc(before.id), after.toMap());
    batch.update(user.collection('assets').doc(before.assetId), {
      'value': FieldValue.increment(after.signedAmount - before.signedAmount),
      'updatedAt': DateTime.now(),
    });

    final synced = await runWrite(batch.commit);
    netWorthRepository.recordToday().ignore();
    return synced;
  }

  /// Xóa giao dịch và hoàn lại giá trị tài sản như trước khi có giao dịch.
  Future<bool> delete(AssetTransaction item) async {
    final user = _user;
    final batch = FirebaseFirestore.instance.batch();
    batch.delete(user.collection('transactions').doc(item.id));
    batch.update(user.collection('assets').doc(item.assetId), {
      'value': FieldValue.increment(-item.signedAmount),
      'updatedAt': DateTime.now(),
    });

    final synced = await runWrite(batch.commit);
    netWorthRepository.recordToday().ignore();
    return synced;
  }
}

final transactionRepository = TransactionRepository();
