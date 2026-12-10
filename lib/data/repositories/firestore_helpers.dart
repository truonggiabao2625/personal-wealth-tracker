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

/// Chạy một lệnh ghi lên Firestore và đổi lỗi sang [DataFailure].
///
/// Khi mất mạng, Firestore vẫn lưu thay đổi trên máy (danh sách cập nhật
/// ngay) và tự gửi lên khi có mạng lại, nhưng lệnh ghi sẽ chờ mãi.
/// Vì vậy sau [timeout] coi như đã lưu xong để màn hình không bị treo.
Future<void> runWrite(
  Future<void> Function() write, {
  Duration timeout = const Duration(seconds: 8),
}) async {
  try {
    await write().timeout(timeout);
  } on TimeoutException {
    // Đã nằm trong hàng chờ trên máy, sẽ tự đồng bộ khi có mạng.
  } on FirebaseException catch (e) {
    throw DataFailure(messageForFirestoreError(e.code));
  }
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
