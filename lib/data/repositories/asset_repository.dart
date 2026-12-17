import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/asset.dart';
import '../models/asset_transaction.dart';
import '../models/goal.dart';
import 'firestore_helpers.dart';
import 'net_worth_repository.dart';

/// Đọc/ghi tài sản tại `users/{uid}/assets`.
class AssetRepository {
  CollectionReference<Map<String, dynamic>> get _assets =>
      currentUserDoc().collection('assets');

  CollectionReference<Map<String, dynamic>> get _transactions =>
      currentUserDoc().collection('transactions');

  CollectionReference<Map<String, dynamic>> get _goals =>
      currentUserDoc().collection('goals');

  /// Danh sách tài sản, tự cập nhật khi có thay đổi. Giá trị lớn nhất lên đầu.
  Stream<List<Asset>> watchAll() =>
      watchList(_assets.orderBy('value', descending: true), Asset.fromMap);

  /// Thêm tài sản mới ([Asset.id] bị bỏ qua, Firestore tự tạo id).
  Future<bool> add(Asset asset) {
    final batch = FirebaseFirestore.instance.batch();
    batch.set(_assets.doc(), asset.copyWith(updatedAt: DateTime.now()).toMap());
    return commitAndRecordNetWorth(batch);
  }

  /// Lưu tài sản đã sửa. Nếu giá trị đổi thì ghi thêm một giao dịch tùy theo
  /// [reason]: giá lên/xuống, nạp/rút, hoặc không ghi gì nếu chỉ sửa số nhập
  /// sai. Đổi tên thì các giao dịch cũ cũng đổi tên theo.
  Future<bool> update({
    required Asset before,
    required Asset after,
    ValueChangeReason reason = ValueChangeReason.price,
  }) async {
    final now = DateTime.now();
    final batch = FirebaseFirestore.instance.batch();
    batch.update(
      _assets.doc(before.id),
      after.copyWith(updatedAt: now).toMap(),
    );

    if (after.name != before.name) {
      for (final doc in await _documentsOf(_transactions, before.id)) {
        batch.update(doc.reference, {'assetName': after.name});
      }
    }

    final transaction = transactionForChange(
      before: before,
      after: after,
      reason: reason,
      now: now,
    );
    if (transaction != null) {
      batch.set(_transactions.doc(), transaction.toMap());
    }

    return commitAndRecordNetWorth(batch);
  }

  /// Xóa tài sản và toàn bộ giao dịch của nó. Mục tiêu đang liên kết được
  /// gỡ liên kết và giữ số đã tích lũy ở giá trị cuối của tài sản.
  Future<bool> delete(Asset asset) async {
    final [transactions, linkedGoals] = await Future.wait([
      _documentsOf(_transactions, asset.id),
      _documentsOf(_goals, asset.id),
    ]);

    final batch = FirebaseFirestore.instance.batch();
    for (final doc in transactions) {
      batch.delete(doc.reference);
    }
    for (final doc in linkedGoals) {
      batch.update(doc.reference, {
        'saved': savedFromAsset(asset),
        'assetId': null,
      });
    }
    batch.delete(_assets.doc(asset.id));

    return commitAndRecordNetWorth(batch);
  }

  /// Các document trong [collection] (giao dịch hoặc mục tiêu) thuộc về tài
  /// sản [assetId], đọc một lần.
  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _documentsOf(
    CollectionReference<Map<String, dynamic>> collection,
    String assetId,
  ) async {
    try {
      final found = await getOrCached(
        collection.where('assetId', isEqualTo: assetId),
      );
      return found.docs;
    } on FirebaseException catch (e) {
      throw DataFailure(messageForFirestoreError(e.code));
    }
  }
}

final assetRepository = AssetRepository();
