import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/asset_transaction.dart';
import 'firestore_helpers.dart';
import 'net_worth_repository.dart';

/// Đọc/ghi giao dịch tại `users/{uid}/transactions` (TV2 – ghi số CN theo đề).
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
  Future<void> add(AssetTransaction item) async {
    final user = _user;
    final batch = FirebaseFirestore.instance.batch();
    batch.set(user.collection('transactions').doc(), item.toMap());
    batch.update(user.collection('assets').doc(item.assetId), {
      'value': FieldValue.increment(item.signedAmount),
      'updatedAt': DateTime.now(),
    });

    await runWrite(batch.commit);
    netWorthRepository.recordToday().ignore();
  }
}

final transactionRepository = TransactionRepository();
