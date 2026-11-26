import 'package:firebase_auth/firebase_auth.dart';

/// Lỗi tài khoản đã được dịch sang tiếng Việt để hiện cho người dùng.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// CN1, CN2, CN3 – Lớp bọc Firebase Auth: đăng ký, đăng nhập, quên mật khẩu,
/// đăng xuất. Màn hình chỉ gọi lớp này, không gọi thẳng FirebaseAuth.
class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;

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

  /// CN1 – Đăng ký: tạo tài khoản rồi lưu họ tên.
  Future<void> register(String name, String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await credential.user?.updateDisplayName(name.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_messageFor(e.code));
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
      case 'network-request-failed':
        return 'Không có kết nối mạng. Kiểm tra Internet rồi thử lại.';
      default:
        return 'Đã có lỗi xảy ra. Vui lòng thử lại.';
    }
  }
}

/// Instance dùng chung cho cả app.
final authRepository = AuthRepository();
