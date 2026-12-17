/// Phiên bản app, phải giống dòng `version:` trong `pubspec.yaml`.
/// Tăng phiên bản thì sửa cả hai nơi; quên thì `flutter test` sẽ báo lỗi.
const appVersion = '1.0.2+3';

/// Phiên bản để hiển thị, vd. "1.0.2 (3)".
String get appVersionLabel {
  final [name, build] = appVersion.split('+');
  return '$name ($build)';
}
