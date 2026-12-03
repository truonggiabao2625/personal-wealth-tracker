import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../data/repositories/firestore_helpers.dart';
import '../../../data/repositories/user_data_repository.dart';

/// Lỗi tài khoản đã được dịch sang tiếng Việt để hiện cho người dùng.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// CN1, CN2, CN3 – Lớp bọc Firebase Auth: đăng ký, đăng nhập, quên mật khẩu,
/// đăng xuất, xóa tài khoản. Màn hình chỉ gọi lớp này, không gọi thẳng FirebaseAuth.
/// Khi đăng ký còn tạo hồ sơ `users/{uid}`: { name, email, createdAt }.
class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  /// Phát mỗi khi đăng nhập hoặc đăng xuất (router dùng để chuyển màn).
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  /// Như [authStateChanges] nhưng phát thêm khi hồ sơ đổi (ví dụ họ tên).
  Stream<User?> userChanges() => _auth.userChanges();

  /// CN2 – Đăng nhập bằng email.
  Future<void> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_messageFor(e.code));
    }
  }

  /// CN1 – Đăng ký: tạo tài khoản, lưu họ tên, rồi tạo hồ sơ
  /// `users/{uid}` trên Firestore (dữ liệu của người dùng nằm dưới đây).
  Future<void> register(String name, String email, String password) async {
    final User user;
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      user = credential.user!;
      await user.updateDisplayName(name.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_messageFor(e.code));
    }

    try {
      await _firestore.collection('users').doc(user.uid).set({
        'name': name.trim(),
        'email': user.email,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException {
      // Tài khoản đã tạo xong, chỉ hồ sơ chưa lưu được.
      throw const AuthFailure(
        'Đã tạo tài khoản nhưng chưa lưu được hồ sơ. Vui lòng thử lại sau.',
      );
    }
  }

  /// CN3 – Gửi thư đặt lại mật khẩu (thư viết bằng tiếng Việt).
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.setLanguageCode('vi');
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_messageFor(e.code));
    }
  }

  Future<void> signOut() => _auth.signOut();

  /// Xóa tài khoản vĩnh viễn: xác nhận lại mật khẩu, xóa toàn bộ dữ liệu
  /// trên Firestore, rồi xóa tài khoản Firebase Auth.
  /// Xong thì `authStateChanges` phát null và router đưa về màn Đăng nhập.
  Future<void> deleteAccount(String password) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw const AuthFailure('Phiên đăng nhập đã hết. Vui lòng đăng nhập lại.');
    }

    // Firebase chỉ cho xóa tài khoản vừa đăng nhập gần đây, nên xác nhận
    // lại mật khẩu trước. Việc này cũng tránh người khác cầm máy xóa nhầm.
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: password),
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-credential' || e.code == 'wrong-password') {
        throw const AuthFailure('Mật khẩu không đúng.');
      }
      throw AuthFailure(_messageFor(e.code));
    }

    try {
      await userDataRepository.deleteAllData(user.uid);
    } on DataFailure catch (e) {
      throw AuthFailure(e.message);
    }

    try {
      await user.delete();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_messageFor(e.code));
    }
  }

  String _messageFor(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Email không hợp lệ.';
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Email hoặc mật khẩu không đúng.';
      case 'email-already-in-use':
        return 'Email này đã được đăng ký.';
      case 'weak-password':
        return 'Mật khẩu quá yếu, cần ít nhất 6 ký tự.';
      case 'too-many-requests':
        return 'Bạn thử quá nhiều lần. Vui lòng đợi một lúc rồi thử lại.';
      case 'requires-recent-login':
        return 'Vui lòng đăng xuất, đăng nhập lại rồi thử lần nữa.';
      case 'network-request-failed':
        return 'Không có kết nối mạng. Kiểm tra Internet rồi thử lại.';
      default:
        return 'Đã có lỗi xảy ra. Vui lòng thử lại.';
    }
  }
}

/// Instance dùng chung cho cả app.
final authRepository = AuthRepository();
