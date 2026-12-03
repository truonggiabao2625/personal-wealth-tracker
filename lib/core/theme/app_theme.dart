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
    const tabular = [FontFeature.tabularFigures()];
    TextStyle font(
      TextStyle? style, [
      FontWeight? weight,
      double? spacing,
      bool useTabular = false,
    ]) {
      return GoogleFonts.beVietnamPro(
        textStyle: style,
        fontWeight: weight,
        letterSpacing: spacing,
        fontFeatures: useTabular ? tabular : null,
      );
    }

    final text = TextTheme(
      displayLarge: font(t.displayLarge, FontWeight.w700, -1, true),
      displayMedium: font(t.displayMedium, FontWeight.w700, -0.5, true),
      displaySmall: font(t.displaySmall, FontWeight.w700, null, true),
      headlineLarge: font(t.headlineLarge, FontWeight.w700, -0.5, true),
      headlineMedium: font(t.headlineMedium, FontWeight.w700, -0.5, true),
      headlineSmall: font(t.headlineSmall, FontWeight.w700, null, true),
      titleLarge: font(t.titleLarge, FontWeight.w700, null, true),
      titleMedium: font(t.titleMedium, FontWeight.w600, null, true),
      titleSmall: font(t.titleSmall, FontWeight.w600, null, true),
      bodyLarge: font(t.bodyLarge),
      bodyMedium: font(t.bodyMedium, null, null, true),
      bodySmall: font(t.bodySmall, null, null, true),
      labelLarge: font(t.labelLarge, FontWeight.w600, 0.2),
      labelMedium: font(t.labelMedium, FontWeight.w500, null, true),
      labelSmall: font(t.labelSmall, FontWeight.w500, null, true),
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
      extensions: const [AppColors.dark],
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
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 44),
          textStyle: text.labelLarge,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
        extendedTextStyle: text.labelLarge?.copyWith(fontSize: 15),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surfaceContainer,
        selectedColor: colors.primary.withValues(alpha: 0.18),
        side: BorderSide(color: colors.outlineVariant),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        labelStyle: text.labelLarge,
        checkmarkColor: colors.primary,
        showCheckmark: false,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          minimumSize: const Size(0, 48),
          selectedBackgroundColor: colors.primary.withValues(alpha: 0.18),
          selectedForegroundColor: colors.primary,
          side: BorderSide(color: colors.outlineVariant),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: colors.outline,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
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

/// Màu bổ sung ngoài ColorScheme: màu tăng/giảm và bảng màu biểu đồ.
/// Lấy ra bằng `AppColors.of(context)`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.gain,
    required this.loss,
    required this.chart,
  });

  /// Số tiền tăng (nạp thêm, lãi).
  final Color gain;

  /// Số tiền giảm (rút ra, lỗ).
  final Color loss;

  /// Bảng màu phân biệt các phần trên biểu đồ (vd. từng loại tài sản).
  final List<Color> chart;

  static const dark = AppColors(
    gain: Color(0xFF66BB6A),
    loss: Color(0xFFEF5350),
    chart: [
      Color(0xFFFFC107), // vàng
      Color(0xFF26C6DA), // xanh ngọc
      Color(0xFF9575CD), // tím
      Color(0xFFFF8A65), // cam san hô
      Color(0xFF66BB6A), // xanh lá
      Color(0xFFF06292), // hồng
      Color(0xFF90A4AE), // xám xanh
    ],
  );

  static AppColors of(BuildContext context) =>
      Theme.of(context).extension<AppColors>() ?? dark;

  /// Màu thứ [index] trong bảng màu biểu đồ (lặp lại nếu vượt quá).
  Color chartColor(int index) => chart[index % chart.length];

  @override
  AppColors copyWith({Color? gain, Color? loss, List<Color>? chart}) {
    return AppColors(
      gain: gain ?? this.gain,
      loss: loss ?? this.loss,
      chart: chart ?? this.chart,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      gain: Color.lerp(gain, other.gain, t)!,
      loss: Color.lerp(loss, other.loss, t)!,
      chart: t < 0.5 ? chart : other.chart,
    );
  }
}
