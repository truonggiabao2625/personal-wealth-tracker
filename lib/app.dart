import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/l10n/language_controller.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'core/update/update_service.dart';
import 'data/models/user_preferences.dart';
import 'l10n/l10n.dart';

class FinVaultApp extends StatefulWidget {
  const FinVaultApp({super.key});

  @override
  State<FinVaultApp> createState() => _FinVaultAppState();
}

class _FinVaultAppState extends State<FinVaultApp> {
  Locale _locale = appLocale;

  @override
  void initState() {
    super.initState();
    languageController.addListener(_onLanguageChanged);
  }

  @override
  void dispose() {
    languageController.removeListener(_onLanguageChanged);
    super.dispose();
  }

  /// Chữ trong app đọc từ biến chung `t`, nên khi đổi ngôn ngữ phải vẽ lại
  /// mọi widget (kể cả widget `const`). Cách này giữ nguyên màn hình đang
  /// mở, không quay về trang đầu.
  void _onLanguageChanged() {
    final next = appLocale;
    if (next == _locale) return;
    setState(() => _locale = next);
    void rebuild(Element element) {
      element.markNeedsBuild();
      element.visitChildren(rebuild);
    }

    (context as Element).visitChildren(rebuild);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemePreference>(
      valueListenable: themeController,
      builder: (context, theme, _) => MaterialApp.router(
        title: 'FinVault',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: switch (theme) {
          ThemePreference.system => ThemeMode.system,
          ThemePreference.light => ThemeMode.light,
          ThemePreference.dark => ThemeMode.dark,
        },
        routerConfig: appRouter,
        scaffoldMessengerKey: updateService.messengerKey,
        // Lịch chọn ngày/giờ, menu Sao chép/Dán, chú thích nút... theo ngôn
        // ngữ đang dùng; ngày luôn theo thứ tự ngày/tháng/năm.
        locale: _locale,
        supportedLocales: supportedAppLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        // Icon thanh trạng thái và thanh điều hướng của hệ thống đổi màu
        // theo giao diện sáng/tối đang dùng.
        builder: (context, child) {
          final theme = Theme.of(context);
          final dark = theme.brightness == Brightness.dark;
          final base = dark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: base.copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: theme.colorScheme.surface,
              systemNavigationBarIconBrightness: dark
                  ? Brightness.light
                  : Brightness.dark,
            ),
            child: child!,
          );
        },
      ),
    );
  }
}
