import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Màu, font chữ và kiểu các thành phần dùng chung cho cả app:
/// tông vàng trên nền đen, font Be Vietnam Pro (dấu tiếng Việt đẹp).
/// Mọi màn hình lấy màu qua `Theme.of(context).colorScheme`, không hardcode.
/// Dark mode (CN27) sau này sẽ thêm bản sáng `light` ở đây.
class AppTheme {
  AppTheme._();

  static const _gold = Color(0xFFFFC107); // vàng hổ phách

  /// Bo góc chung cho nút, ô nhập, thẻ.
  static const radius = 16.0;

  static final ColorScheme _darkScheme = ColorScheme.fromSeed(
    seedColor: _gold,
    brightness: Brightness.dark,
  ).copyWith(
    // Màu chính: vàng tươi, chữ trên nền vàng là đen.
    primary: _gold,
    onPrimary: Colors.black,
    // Ô chọn trên thanh tab: nền vàng, icon đen.
    secondaryContainer: _gold,
    onSecondaryContainer: Colors.black,
    // Nền và các lớp bề mặt: đen / xám rất tối, không ngả màu.
    surface: const Color(0xFF0D0D0D),
    surfaceContainerLowest: Colors.black,
    surfaceContainerLow: const Color(0xFF141414),
    surfaceContainer: const Color(0xFF1A1A1A),
    surfaceContainerHigh: const Color(0xFF222222),
    surfaceContainerHighest: const Color(0xFF2B2B2B),
    onSurface: const Color(0xFFF2F2F2),
    onSurfaceVariant: const Color(0xFFB3B3B3),
    outline: const Color(0xFF4D4D4D),
    outlineVariant: const Color(0xFF2E2E2E),
  );

  static final ThemeData dark = _build(_darkScheme);

  static ThemeData _build(ColorScheme colors) {
    final base = ThemeData(colorScheme: colors);

    // Font Be Vietnam Pro cho mọi cỡ chữ, tiêu đề đậm hơn mặc định.
    // (Không dùng beVietnamProTextTheme vì nó trả về TextTheme của
    // package material_ui, khác kiểu với flutter/material app đang dùng.)
    final t = base.textTheme;
    TextStyle font(TextStyle? style, [FontWeight? weight, double? spacing]) {
      return GoogleFonts.beVietnamPro(
        textStyle: style,
        fontWeight: weight,
        letterSpacing: spacing,
      );
    }

    final text = TextTheme(
      displayLarge: font(t.displayLarge, FontWeight.w700, -1),
      displayMedium: font(t.displayMedium, FontWeight.w700, -0.5),
      displaySmall: font(t.displaySmall, FontWeight.w700),
      headlineLarge: font(t.headlineLarge, FontWeight.w700, -0.5),
      headlineMedium: font(t.headlineMedium, FontWeight.w700, -0.5),
      headlineSmall: font(t.headlineSmall, FontWeight.w700),
      titleLarge: font(t.titleLarge, FontWeight.w700),
      titleMedium: font(t.titleMedium, FontWeight.w600),
      titleSmall: font(t.titleSmall, FontWeight.w600),
      bodyLarge: font(t.bodyLarge),
      bodyMedium: font(t.bodyMedium),
      bodySmall: font(t.bodySmall),
      labelLarge: font(t.labelLarge, FontWeight.w600, 0.2),
      labelMedium: font(t.labelMedium, FontWeight.w500),
      labelSmall: font(t.labelSmall, FontWeight.w500),
    ).apply(
      bodyColor: colors.onSurface,
      displayColor: colors.onSurface,
    );

    final rounded = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );
    const buttonSize = Size.fromHeight(54);

    OutlineInputBorder inputBorder(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return base.copyWith(
      textTheme: text,
      scaffoldBackgroundColor: colors.surface,
      appBarTheme: AppBarThemeData(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          shape: rounded,
          textStyle: text.labelLarge?.copyWith(fontSize: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          shape: rounded,
          side: BorderSide(color: colors.outline),
          textStyle: text.labelLarge?.copyWith(fontSize: 16),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(textStyle: text.labelLarge),
      ),
      // Ô nhập: nền xám tối, viền mờ, bấm vào thì viền vàng.
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: colors.surfaceContainerHigh,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        border: inputBorder(colors.outlineVariant),
        enabledBorder: inputBorder(colors.outlineVariant),
        focusedBorder: inputBorder(colors.primary, 1.5),
        errorBorder: inputBorder(colors.error),
        focusedErrorBorder: inputBorder(colors.error, 1.5),
        prefixIconColor: colors.onSurfaceVariant,
        suffixIconColor: colors.onSurfaceVariant,
      ),
      cardTheme: CardThemeData(
        color: colors.surfaceContainer,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius + 4),
          side: BorderSide(color: colors.outlineVariant),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colors.onSurfaceVariant,
        titleTextStyle: text.titleMedium,
        subtitleTextStyle:
            text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      ),
      dividerTheme: DividerThemeData(
        color: colors.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        indicatorColor: colors.primary,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return text.labelMedium?.copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? colors.primary : colors.onSurfaceVariant,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.surfaceContainerHighest,
        contentTextStyle: text.bodyMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius + 8),
        ),
        titleTextStyle: text.titleLarge,
        contentTextStyle:
            text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
      ),
    );
  }
}
