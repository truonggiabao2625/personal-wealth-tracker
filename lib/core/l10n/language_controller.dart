import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../../data/models/user_preferences.dart';
import '../../data/repositories/preferences_repository.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../l10n/l10n.dart';

/// Ngôn ngữ đang dùng. Giống giao diện sáng/tối: đọc từ cài đặt của người
/// đăng nhập (lưu trên Firestore), chưa đăng nhập thì theo điện thoại.
class LanguageController extends ValueNotifier<AppLanguage> {
  LanguageController() : super(AppLanguage.system) {
    _authSub = authRepository.authStateChanges().listen(_onAuthChanged);
  }

  late final StreamSubscription<Object?> _authSub;
  StreamSubscription<UserPreferences>? _prefsSub;

  /// Ngôn ngữ thật sự đang hiển thị (vi hoặc en).
  Locale get locale => appLocale;

  @override
  set value(AppLanguage language) {
    setAppStrings(localeOf(language));
    super.value = language;
  }

  void _onAuthChanged(Object? user) {
    _prefsSub?.cancel();
    _prefsSub = null;
    if (user == null) {
      value = AppLanguage.system;
      return;
    }
    _prefsSub = preferencesRepository.watch().listen(
      (prefs) => value = prefs.language,
      onError: (_) {},
    );
  }

  /// Đổi ngôn ngữ ngay trên máy rồi lưu lên Firestore.
  Future<void> set(AppLanguage language) async {
    value = language;
    await preferencesRepository.setLanguage(language);
  }

  static Locale localeOf(AppLanguage language) => switch (language) {
    AppLanguage.system => resolveAppLocale(PlatformDispatcher.instance.locale),
    AppLanguage.vi => const Locale('vi'),
    AppLanguage.en => const Locale('en'),
  };

  @override
  void dispose() {
    _authSub.cancel();
    _prefsSub?.cancel();
    super.dispose();
  }
}

final languageController = LanguageController();
