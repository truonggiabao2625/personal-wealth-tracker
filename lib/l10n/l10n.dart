import 'dart:ui';

import 'app_localizations.dart';

export 'app_localizations.dart';

/// Các ngôn ngữ app hỗ trợ. Tiếng Việt là mặc định.
const supportedAppLocales = [Locale('vi'), Locale('en')];

AppLocalizations _strings = lookupAppLocalizations(
  resolveAppLocale(PlatformDispatcher.instance.locale),
);

/// Chữ hiển thị theo ngôn ngữ đang dùng, vd. `t.save`.
///
/// Dùng biến chung thay cho `AppLocalizations.of(context)` để cả những chỗ
/// không có `context` (thông báo lỗi, tên loại tài sản, file CSV, thông báo
/// nhắc) cũng đổi ngôn ngữ được. Khi đổi ngôn ngữ, app vẽ lại toàn bộ
/// màn hình (xem `FinVaultApp`).
AppLocalizations get t => _strings;

/// Ngôn ngữ đang dùng.
Locale get appLocale => Locale(_strings.localeName);

/// Đổi ngôn ngữ cho [t]. Chỉ `LanguageController` gọi hàm này.
void setAppStrings(Locale locale) {
  _strings = lookupAppLocalizations(resolveAppLocale(locale));
}

/// Điện thoại để tiếng Anh thì dùng tiếng Anh, còn lại dùng tiếng Việt.
Locale resolveAppLocale(Locale device) =>
    device.languageCode == 'en' ? const Locale('en') : const Locale('vi');
