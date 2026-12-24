import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../l10n/l10n.dart';

/// Lỗi đọc/ghi dữ liệu đã dịch sang tiếng Việt để hiện cho người dùng.
class DataFailure implements Exception {
  const DataFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Document `users/{uid}` của người đang đăng nhập.
/// Mọi dữ liệu của một người nằm dưới document này.
DocumentReference<Map<String, dynamic>> currentUserDoc() {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) {
    throw DataFailure(t.errSessionExpired);
  }
  return FirebaseFirestore.instance.collection('users').doc(user.uid);
}

/// Nghe một danh sách trên Firestore, đổi mỗi document thành đối tượng bằng
/// [fromMap]. Dữ liệu đổi ở đâu thì danh sách mới cũng tự được phát ra.
Stream<List<T>> watchList<T>(
  Query<Map<String, dynamic>> query,
  T Function(String id, Map<String, dynamic> map) fromMap,
) {
  return query.snapshots().map(
    (snap) => [for (final doc in snap.docs) fromMap(doc.id, doc.data())],
  );
}

/// Chạy một lệnh ghi lên Firestore và đổi lỗi sang [DataFailure].
///
/// Khi mất mạng, Firestore vẫn lưu thay đổi trên máy (danh sách cập nhật
/// ngay) và tự gửi lên khi có mạng lại, nhưng lệnh ghi sẽ chờ mãi.
/// Vì vậy sau [timeout] coi như đã lưu xong để màn hình không bị treo.
///
/// Trả về true nếu máy chủ đã nhận, false nếu mới lưu trên máy và còn chờ
/// đồng bộ (truyền vào `showSaved` để báo cho người dùng biết).
Future<bool> runWrite(
  Future<void> Function() write, {
  Duration timeout = const Duration(seconds: 3),
}) async {
  try {
    await write().timeout(timeout);
    return true;
  } on TimeoutException {
    // Đã nằm trong hàng chờ trên máy, sẽ tự đồng bộ khi có mạng.
    return false;
  } on FirebaseException catch (e) {
    throw DataFailure(messageForFirestoreError(e.code));
  }
}

/// Đọc một lần; mạng chậm hoặc mất thì dùng dữ liệu đang có trên máy
/// thay vì chờ lâu.
Future<QuerySnapshot<Map<String, dynamic>>> getOrCached(
  Query<Map<String, dynamic>> query,
) {
  return query.get().timeout(
    const Duration(seconds: 3),
    onTimeout: () => query.get(const GetOptions(source: Source.cache)),
  );
}

/// Câu báo lỗi tiếng Việt cho mã lỗi Firestore.
String messageForFirestoreError(String code) {
  switch (code) {
    case 'permission-denied':
      return t.errPermissionDenied;
    case 'unavailable':
    case 'deadline-exceeded':
      return t.errNoConnection;
    case 'not-found':
      return t.errNotFound;
    case 'resource-exhausted':
      return t.errOverloaded;
    default:
      return t.errSaveFailed;
  }
}
