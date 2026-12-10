import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/asset.dart';
import '../models/asset_transaction.dart';
import 'firestore_helpers.dart';
import 'net_worth_repository.dart';

/// Đọc/ghi tài sản tại `users/{uid}/assets`.
class AssetRepository {
  CollectionReference<Map<String, dynamic>> get _assets =>
      currentUserDoc().collection('assets');

  CollectionReference<Map<String, dynamic>> get _transactions =>
      currentUserDoc().collection('transactions');

  /// Danh sách tài sản, tự cập nhật khi có thay đổi. Giá trị lớn nhất lên đầu.
  Stream<List<Asset>> watchAll() {
    return _assets.orderBy('value', descending: true).snapshots().map(
          (snap) => [
            for (final doc in snap.docs) Asset.fromMap(doc.id, doc.data()),
          ],
        );
  }

  /// Thêm tài sản mới ([Asset.id] bị bỏ qua, Firestore tự tạo id).
  Future<void> add(Asset asset) async {
    await runWrite(
      () => _assets.add(asset.copyWith(updatedAt: DateTime.now()).toMap()),
    );
    netWorthRepository.recordToday().ignore();
  }

  /// Lưu tài sản đã sửa. Nếu giá trị đổi, ghi thêm một giao dịch
  /// "Điều chỉnh giá" để lịch sử khớp với giá trị mới.
  Future<void> update({required Asset before, required Asset after}) async {
    final now = DateTime.now();
    final batch = FirebaseFirestore.instance.batch();
    batch.update(_assets.doc(before.id), after.copyWith(updatedAt: now).toMap());

    final change = after.value - before.value;
    if (change != 0) {
      final adjust = AssetTransaction(
        id: '',
        assetId: before.id,
        assetName: after.name,
        type: TransactionType.adjust,
        amount: change,
        date: now,
        // Để trống: màn hình tự hiện "Cập nhật giá trị" theo ngôn ngữ đang
        // dùng (xem `displayNote`).
        note: '',
      );
      batch.set(_transactions.doc(), adjust.toMap());
    }

    await runWrite(batch.commit);
    netWorthRepository.recordToday().ignore();
  }

  /// Xóa tài sản và toàn bộ giao dịch của nó.
  Future<void> delete(Asset asset) async {
    final QuerySnapshot<Map<String, dynamic>> related;
    try {
      related =
          await _transactions.where('assetId', isEqualTo: asset.id).get();
    } on FirebaseException catch (e) {
      throw DataFailure(messageForFirestoreError(e.code));
    }

    final batch = FirebaseFirestore.instance.batch();
    for (final doc in related.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_assets.doc(asset.id));

    await runWrite(batch.commit);
    netWorthRepository.recordToday().ignore();
  }
}

final assetRepository = AssetRepository();
