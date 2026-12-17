import 'package:flutter/material.dart';

import '../../data/models/user_preferences.dart';
import '../../data/repositories/preferences_repository.dart';

/// Giao diện sáng/tối đang dùng. Đọc từ cài đặt của người đăng nhập (lưu
/// trên Firestore nên đổi máy vẫn giữ); chưa đăng nhập thì theo điện thoại.
///
/// `ValueNotifier` là một biến biết báo khi đổi giá trị: `app.dart` nghe nó
/// để vẽ lại cả app.
class ThemeController extends ValueNotifier<ThemePreference> {
  ThemeController() : super(ThemePreference.system) {
    listenToPreferences((prefs) => value = prefs.theme);
  }

  /// Đổi giao diện ngay trên máy rồi lưu lên Firestore.
  Future<void> set(ThemePreference theme) async {
    value = theme;
    await preferencesRepository.setTheme(theme);
  }
}

final themeController = ThemeController();
