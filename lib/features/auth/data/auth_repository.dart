import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../data/repositories/firestore_helpers.dart';
import '../../../data/repositories/user_data_repository.dart';
import '../../../l10n/l10n.dart';

/// Lỗi tài khoản đã được dịch sang tiếng Việt để hiện cho người dùng.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Lớp bọc Firebase Auth: đăng ký, đăng nhập (email hoặc
/// Google), quên mật khẩu, đăng xuất, xóa tài khoản. Màn hình chỉ gọi lớp này,
/// không gọi thẳng FirebaseAuth.
/// Khi tạo tài khoản mới còn tạo hồ sơ `users/{uid}`: { name, email, createdAt }.
class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _google = GoogleSignIn.instance;

  /// Lần gọi `initialize` của Google Sign-In (chỉ được gọi một lần).
  Future<void>? _googleInit;

  User? get currentUser => _auth.currentUser;

  /// true nếu tài khoản hiện tại có mật khẩu (đăng ký bằng email).
  /// Tài khoản chỉ đăng nhập bằng Google thì không có mật khẩu.
  bool get hasPassword =>
      _auth.currentUser?.providerData.any(
        (info) => info.providerId == EmailAuthProvider.PROVIDER_ID,
      ) ??
      false;

  /// Phát mỗi khi đăng nhập hoặc đăng xuất (router dùng để chuyển màn).
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  /// Như [authStateChanges] nhưng phát thêm khi hồ sơ đổi (ví dụ họ tên).
  Stream<User?> userChanges() => _auth.userChanges();

  /// Đăng nhập bằng email.
  Future<void> signIn(String email, String password) async {
    await _translateErrors(
      () => _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      ),
    );
  }

  /// Đăng ký: tạo tài khoản, lưu họ tên, rồi tạo hồ sơ
  /// `users/{uid}` trên Firestore (dữ liệu của người dùng nằm dưới đây).
  Future<void> register(String name, String email, String password) async {
    final user = await _translateErrors(() async {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await credential.user!.updateDisplayName(name.trim());
      return credential.user!;
    });
    await _createProfile(user, name.trim());
  }

  /// Đăng nhập bằng tài khoản Google. Lần đầu đăng nhập sẽ tự tạo
  /// tài khoản FinVault, nên màn Đăng ký cũng dùng hàm này.
  /// Trả về false nếu người dùng đóng hộp chọn tài khoản (không phải lỗi).
  Future<bool> signInWithGoogle() async {
    final credential = await _googleCredential();
    if (credential == null) return false;

    final result = await _translateErrors(
      () => _auth.signInWithCredential(credential),
    );
    final user = result.user!;
    if (result.additionalUserInfo?.isNewUser ?? false) {
      await _createProfile(user, user.displayName ?? '');
    }
    return true;
  }

  /// Mở hộp chọn tài khoản Google và đổi kết quả thành thông tin đăng nhập
  /// cho Firebase. Trả về null nếu người dùng bấm hủy.
  Future<OAuthCredential?> _googleCredential() async {
    try {
      // Không cần truyền mã client: Android tự đọc từ google-services.json.
      await (_googleInit ??= _google.initialize());
      final account = await _google.authenticate();
      final idToken = account.authentication.idToken;
      return GoogleAuthProvider.credential(idToken: idToken);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      throw AuthFailure(_googleMessageFor(e.code));
    }
  }

  /// Tạo hồ sơ `users/{uid}` cho tài khoản mới (dữ liệu nằm dưới đây).
  Future<void> _createProfile(User user, String name) async {
    try {
      await _firestore.collection('users').doc(user.uid).set({
        'name': name,
        'email': user.email,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException {
      // Tài khoản đã tạo xong, chỉ hồ sơ chưa lưu được.
      throw AuthFailure(t.errProfileNotSaved);
    }
  }

  /// Gửi thư đặt lại mật khẩu (thư viết bằng tiếng Việt).
  Future<void> sendPasswordReset(String email) async {
    await _translateErrors(() async {
      await _auth.setLanguageCode(t.localeName);
      await _auth.sendPasswordResetEmail(email: email.trim());
    });
  }

  /// Đổi tên hiển thị: cập nhật cả Firebase Auth và hồ sơ `users/{uid}`.
  Future<void> updateDisplayName(String name) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw AuthFailure(t.errSessionExpired);
    }
    final trimmed = name.trim();
    await _translateErrors(() async {
      await user.updateDisplayName(trimmed);
      // Tải lại để userChanges phát tên mới cho các màn đang hiện.
      await user.reload();
      await runWrite(
        () => _firestore.collection('users').doc(user.uid).set({
          'name': trimmed,
        }, SetOptions(merge: true)),
      );
    });
  }

  /// Đổi mật khẩu (chỉ tài khoản đăng ký bằng email): xác nhận mật khẩu
  /// hiện tại rồi đặt mật khẩu mới.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw AuthFailure(t.errSessionExpired);
    }
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: currentPassword),
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-credential' || e.code == 'wrong-password') {
        throw AuthFailure(t.errCurrentPasswordWrong);
      }
      throw AuthFailure(_messageFor(e.code));
    }
    await _translateErrors(() => user.updatePassword(newPassword));
  }

  Future<void> signOut() async {
    await _signOutGoogle();
    await _auth.signOut();
  }

  /// Đăng xuất khỏi Google trên máy để lần sau được chọn lại tài khoản.
  /// Chỉ cần khi đã từng mở đăng nhập Google; lỗi ở đây không chặn đăng xuất.
  Future<void> _signOutGoogle() async {
    if (_googleInit == null) return;
    try {
      await _googleInit;
      await _google.signOut();
    } on GoogleSignInException {
      // Bỏ qua: vẫn đăng xuất khỏi FinVault bình thường.
    }
  }

  /// Xóa tài khoản vĩnh viễn: xác nhận lại danh tính, xóa toàn bộ dữ liệu
  /// trên Firestore, rồi xóa tài khoản Firebase Auth.
  /// Tài khoản có mật khẩu thì truyền [password]; tài khoản Google thì để
  /// null, app sẽ mở hộp chọn tài khoản Google để xác nhận.
  /// Trả về false nếu người dùng hủy bước xác nhận Google.
  /// Xong thì `authStateChanges` phát null và router đưa về màn Đăng nhập.
  Future<bool> deleteAccount({String? password}) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw AuthFailure(t.errSessionExpired);
    }

    // Firebase chỉ cho xóa tài khoản vừa đăng nhập gần đây, nên xác nhận
    // lại trước. Việc này cũng tránh người khác cầm máy xóa nhầm.
    final AuthCredential credential;
    if (password != null) {
      credential = EmailAuthProvider.credential(
        email: email,
        password: password,
      );
    } else {
      final google = await _googleCredential();
      if (google == null) return false;
      credential = google;
    }
    try {
      await user.reauthenticateWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      if (password != null &&
          (e.code == 'invalid-credential' || e.code == 'wrong-password')) {
        throw AuthFailure(t.errPasswordWrong);
      }
      if (e.code == 'user-mismatch') {
        throw AuthFailure(t.errGoogleAccountMismatch);
      }
      throw AuthFailure(_messageFor(e.code));
    }

    // Xóa dữ liệu trước: xóa tài khoản rồi thì không còn quyền xóa dữ liệu.
    await _translateErrors(() async {
      await userDataRepository.deleteAllData(user.uid);
      await user.delete();
    });
    await _signOutGoogle();
    return true;
  }

  /// Chạy [action]; nếu Firebase báo lỗi thì đổi sang [AuthFailure] với câu
  /// tiếng Việt để màn hình chỉ việc hiện ra.
  Future<R> _translateErrors<R>(Future<R> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_messageFor(e.code));
    } on DataFailure catch (e) {
      throw AuthFailure(e.message);
    }
  }

  String _googleMessageFor(GoogleSignInExceptionCode code) {
    switch (code) {
      case GoogleSignInExceptionCode.clientConfigurationError:
      case GoogleSignInExceptionCode.providerConfigurationError:
        return t.errGoogleNotConfigured;
      case GoogleSignInExceptionCode.interrupted:
        return t.errGoogleInterrupted;
      case GoogleSignInExceptionCode.uiUnavailable:
        return t.errGooglePickerUnavailable;
      default:
        return t.errGoogleFailed;
    }
  }

  String _messageFor(String code) {
    switch (code) {
      case 'invalid-email':
        return t.errEmailInvalid;
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return t.errWrongCredentials;
      case 'email-already-in-use':
        return t.errEmailInUse;
      case 'weak-password':
        return t.errWeakPassword;
      case 'too-many-requests':
        return t.errTooManyRequests;
      case 'requires-recent-login':
        return t.errRequiresRecentLogin;
      case 'network-request-failed':
        return t.errNoNetwork;
      case 'user-disabled':
        return t.errUserDisabled;
      case 'operation-not-allowed':
        return t.errProviderDisabled;
      case 'account-exists-with-different-credential':
        return t.errUseEmailPassword;
      default:
        return t.errGeneric;
    }
  }
}

/// Instance dùng chung cho cả app.
final authRepository = AuthRepository();
