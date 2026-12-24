import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../../data/models/user_preferences.dart';
import '../../data/repositories/preferences_repository.dart';
import '../../l10n/l10n.dart';

/// Ngôn ngữ đang dùng. Giống giao diện sáng/tối: đọc từ cài đặt của người
/// đăng nhập (lưu trên Firestore), chưa đăng nhập thì theo điện thoại.
class LanguageController extends ValueNotifier<AppLanguage> {
  LanguageController() : super(AppLanguage.system) {
    listenToPreferences((prefs) => value = prefs.language);
  }

  /// Nạp bộ chữ của ngôn ngữ mới trước, rồi mới báo cho màn hình vẽ lại.
  @override
  set value(AppLanguage language) {
    setAppStrings(_localeOf(language));
    super.value = language;
  }

  /// Đổi ngôn ngữ ngay trên máy rồi lưu lên Firestore.
  Future<void> set(AppLanguage language) async {
    value = language;
    await preferencesRepository.setLanguage(language);
  }

  static Locale _localeOf(AppLanguage language) => switch (language) {
    AppLanguage.system => resolveAppLocale(PlatformDispatcher.instance.locale),
    AppLanguage.vi => const Locale('vi'),
    AppLanguage.en => const Locale('en'),
  };
}

final languageController = LanguageController();
