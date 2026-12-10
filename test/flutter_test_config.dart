import 'dart:async';
import 'dart:ui';

import 'package:finvault_mobile/l10n/l10n.dart';

/// Flutter tự chạy hàm này trước mọi file test. Máy chạy test thường để
/// tiếng Anh, nên đặt tiếng Việt cho khớp với các câu chữ trong test.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  setAppStrings(const Locale('vi'));
  await testMain();
}
