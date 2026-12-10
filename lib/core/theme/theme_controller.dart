import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/models/user_preferences.dart';
import '../../data/repositories/preferences_repository.dart';
import '../../features/auth/data/auth_repository.dart';

/// Giao diện sáng/tối đang dùng. Đọc từ cài đặt của người đăng nhập
/// (lưu trên Firestore nên đổi máy vẫn giữ); chưa đăng nhập thì theo
/// điện thoại.
class ThemeController extends ValueNotifier<ThemeMode> {
  ThemeController() : super(ThemeMode.system) {
    _authSub = authRepository.authStateChanges().listen(_onAuthChanged);
  }

  late final StreamSubscription<Object?> _authSub;
  StreamSubscription<UserPreferences>? _prefsSub;

  void _onAuthChanged(Object? user) {
    _prefsSub?.cancel();
    _prefsSub = null;
    if (user == null) {
      value = ThemeMode.system;
      return;
    }
    _prefsSub = preferencesRepository.watch().listen(
      (prefs) => value = toThemeMode(prefs.theme),
      onError: (_) {},
    );
  }

  /// Đổi giao diện ngay trên máy rồi lưu lên Firestore.
  Future<void> set(ThemePreference theme) async {
    value = toThemeMode(theme);
    await preferencesRepository.setTheme(theme);
  }

  static ThemeMode toThemeMode(ThemePreference theme) {
    switch (theme) {
      case ThemePreference.system:
        return ThemeMode.system;
      case ThemePreference.light:
        return ThemeMode.light;
      case ThemePreference.dark:
        return ThemeMode.dark;
    }
  }

  @override
  void dispose() {
    _authSub.cancel();
    _prefsSub?.cancel();
    super.dispose();
  }
}

final themeController = ThemeController();
