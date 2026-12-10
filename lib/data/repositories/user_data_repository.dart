import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'firestore_helpers.dart';

/// Xóa toàn bộ dữ liệu của một người dùng trên Firestore: các collection
/// con dưới `users/{uid}` rồi tới chính hồ sơ `users/{uid}`.
/// Dùng khi xóa tài khoản (Google Play yêu cầu xóa cả dữ liệu).
class UserDataRepository {
  /// Các collection con đang có dưới `users/{uid}`.
  /// Thêm collection mới cho người dùng thì nhớ thêm tên vào đây.
  static const subcollections = [
    'assets',
    'transactions',
    'goals',
    'netWorth',
    'settings',
  ];

  /// Một batch Firestore ghi tối đa 500 thao tác.
  static const _batchLimit = 450;

  Future<void> deleteAllData(String uid) async {
    final userDoc = FirebaseFirestore.instance.collection('users').doc(uid);
    try {
      for (final name in subcollections) {
        // Đọc thẳng từ máy chủ: nếu đang mất mạng sẽ báo lỗi ngay,
        // tránh trường hợp xóa tài khoản rồi mà dữ liệu vẫn còn.
        final snap = await userDoc
            .collection(name)
            .get(const GetOptions(source: Source.server))
            .timeout(const Duration(seconds: 20));
        for (var i = 0; i < snap.docs.length; i += _batchLimit) {
          final batch = FirebaseFirestore.instance.batch();
          for (final doc in snap.docs.skip(i).take(_batchLimit)) {
            batch.delete(doc.reference);
          }
          await batch.commit().timeout(const Duration(seconds: 20));
        }
      }
      await userDoc.delete().timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw const DataFailure(
        'Không kết nối được máy chủ. Kiểm tra Internet rồi thử lại.',
      );
    } on FirebaseException catch (e) {
      throw DataFailure(messageForFirestoreError(e.code));
    }
  }
}

final userDataRepository = UserDataRepository();
