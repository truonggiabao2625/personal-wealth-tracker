import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Màu, font chữ và kiểu các thành phần dùng chung cho cả app:
/// phong cách trắng đen tối giản, điểm nhấn cam cháy, góc bo nhỏ,
/// font Be Vietnam Pro (dấu tiếng Việt đẹp).
/// Mọi màn hình lấy màu qua `Theme.of(context).colorScheme`, không hardcode.
class AppTheme {
  AppTheme._();

  static const _ink = Color(0xFF0A0A0A); // đen mực
  static const _orange = Color(0xFFFF5A1F); // cam cháy

  /// Bo góc chung cho nút, ô nhập, thẻ (nhỏ để có cảm giác vuông vức).
  static const radius = 6.0;

  static final ColorScheme _lightScheme =
      ColorScheme.fromSeed(
        seedColor: _orange,
        brightness: Brightness.light,
      ).copyWith(
        // Màu chính: đen, chữ trên nền đen là trắng.
        primary: _ink,
        onPrimary: Colors.white,
        primaryContainer: const Color(0xFFEDEDED),
        onPrimaryContainer: _ink,
        // Ô chọn trên thanh tab: nền đen, icon trắng.
        secondary: _ink,
        onSecondary: Colors.white,
        secondaryContainer: _ink,
        onSecondaryContainer: Colors.white,
        // Màu nhấn: cam cháy.
        tertiary: _orange,
        onTertiary: Colors.white,
        tertiaryContainer: const Color(0xFFFFE3D8),
        onTertiaryContainer: const Color(0xFF7A2300),
        error: const Color(0xFFD32F2F),
        // Nền trắng, các lớp bề mặt xám rất nhạt, không ngả màu.
        surface: Colors.white,
        surfaceContainerLowest: Colors.white,
        surfaceContainerLow: const Color(0xFFF7F7F7),
        surfaceContainer: const Color(0xFFF2F2F2),
        surfaceContainerHigh: const Color(0xFFEBEBEB),
        surfaceContainerHighest: const Color(0xFFE2E2E2),
        onSurface: _ink,
        onSurfaceVariant: const Color(0xFF666666),
        outline: const Color(0xFF8C8C8C),
        outlineVariant: const Color(0xFFDEDEDE),
      );

  /// Giao diện tối: đảo trắng/đen, vẫn giữ điểm nhấn cam cháy.
  static final ColorScheme _darkScheme =
      ColorScheme.fromSeed(
        seedColor: _orange,
        brightness: Brightness.dark,
      ).copyWith(
        // Màu chính: trắng ngà, chữ trên nền trắng là đen.
        primary: _paper,
        onPrimary: _ink,
        primaryContainer: const Color(0xFF2A2A2A),
        onPrimaryContainer: _paper,
        secondary: _paper,
        onSecondary: _ink,
        secondaryContainer: _paper,
        onSecondaryContainer: _ink,
        tertiary: _orange,
        onTertiary: Colors.white,
        tertiaryContainer: const Color(0xFF3D1A0C),
        onTertiaryContainer: const Color(0xFFFFD2C0),
        error: const Color(0xFFFF6B6B),
        // Nền đen, các lớp bề mặt xám đậm dần.
        surface: const Color(0xFF0E0E0E),
        surfaceContainerLowest: const Color(0xFF080808),
        surfaceContainerLow: const Color(0xFF151515),
        surfaceContainer: const Color(0xFF1B1B1B),
        surfaceContainerHigh: const Color(0xFF242424),
        surfaceContainerHighest: const Color(0xFF2E2E2E),
        onSurface: _paper,
        onSurfaceVariant: const Color(0xFFA6A6A6),
        outline: const Color(0xFF707070),
        outlineVariant: const Color(0xFF2E2E2E),
      );

  static const _paper = Color(0xFFF2F2F2); // trắng ngà

  static final ThemeData light = _build(_lightScheme, AppColors.light);
  static final ThemeData dark = _build(_darkScheme, AppColors.dark);

  static ThemeData _build(ColorScheme colors, AppColors appColors) {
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
    ).apply(bodyColor: colors.onSurface, displayColor: colors.onSurface);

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
      extensions: [appColors],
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
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
        extendedTextStyle: text.labelLarge?.copyWith(fontSize: 15),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surfaceContainer,
        // Ô đang chọn: nền cam nhạt.
        selectedColor: colors.tertiaryContainer,
        side: BorderSide(color: colors.outlineVariant),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
        labelStyle: text.labelLarge,
        checkmarkColor: colors.primary,
        showCheckmark: false,
        // Mặc định icon của ô đang chọn lấy màu onSecondaryContainer: trắng
        // trên nền cam nhạt (sáng), đen trên nền nâu (tối), rất khó thấy.
        iconTheme: IconThemeData(color: colors.onSurface, size: 18),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          minimumSize: const Size(0, 48),
          selectedBackgroundColor: colors.primary,
          selectedForegroundColor: colors.onPrimary,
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
          borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
        ),
      ),
      // Ô nhập: nền xám nhạt, viền mờ, bấm vào thì viền đen.
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: colors.surfaceContainerHigh,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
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
        subtitleTextStyle: text.bodyMedium?.copyWith(
          color: colors.onSurfaceVariant,
        ),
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
        // Thông báo nền đen chữ trắng.
        backgroundColor: colors.primary,
        contentTextStyle: text.bodyMedium?.copyWith(color: colors.onPrimary),
        actionTextColor: colors.tertiary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius + 8),
        ),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: colors.onSurfaceVariant,
        ),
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
    required this.neutral,
    required this.chart,
  });

  /// Số tiền tăng (nạp thêm, lãi): xanh lá.
  final Color gain;

  /// Số tiền giảm (rút ra, lỗ): đỏ.
  final Color loss;

  /// Số tiền bằng 0, không tăng không giảm: màu chữ thường.
  final Color neutral;

  /// Màu riêng của từng loại tài sản, theo đúng thứ tự trong `AssetType`:
  /// tiền mặt, tiết kiệm, vàng, chứng khoán, tiền số, bất động sản, khác.
  final List<Color> chart;

  // Các màu dưới đây đã được kiểm tra: đủ tương phản với nền thẻ, và mọi cặp
  // màu vẫn phân biệt được với người mù màu đỏ - lục.
  static const light = AppColors(
    gain: Color(0xFF0B7A55),
    loss: Color(0xFFC62828),
    neutral: Color(0xFF0A0A0A),
    chart: [
      Color(0xFF1E9A7A), // tiền mặt: xanh ngọc
      Color(0xFF398AEA), // tiết kiệm: xanh dương
      Color(0xFFBC8021), // vàng: vàng
      Color(0xFF6734D8), // chứng khoán: tím
      Color(0xFFBA0495), // tiền số: hồng đậm
      Color(0xFFB12B00), // bất động sản: đỏ gạch
      Color(0xFF575757), // khác: xám
    ],
  );

  /// Bản tối: cùng các màu đó nhưng sáng hơn để nổi trên nền đen.
  static const dark = AppColors(
    gain: Color(0xFF4ADE80),
    loss: Color(0xFFFA5C55),
    neutral: Color(0xFFF2F2F2),
    chart: [
      Color(0xFF16B991),
      Color(0xFF26A2FE),
      Color(0xFFCA9406),
      Color(0xFF8350F4),
      Color(0xFFDB39B3),
      Color(0xFFD03602),
      Color(0xFF717171),
    ],
  );

  static AppColors of(BuildContext context) =>
      Theme.of(context).extension<AppColors>() ?? light;

  /// Màu cho một số tiền có dấu: dương là [gain], âm là [loss].
  Color forAmount(int amount) {
    if (amount == 0) return neutral;
    return amount > 0 ? gain : loss;
  }

  /// Màu thứ [index] trong bảng màu biểu đồ (lặp lại nếu vượt quá).
  Color chartColor(int index) => chart[index % chart.length];

  @override
  AppColors copyWith({
    Color? gain,
    Color? loss,
    Color? neutral,
    List<Color>? chart,
  }) {
    return AppColors(
      gain: gain ?? this.gain,
      loss: loss ?? this.loss,
      neutral: neutral ?? this.neutral,
      chart: chart ?? this.chart,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      gain: Color.lerp(gain, other.gain, t)!,
      loss: Color.lerp(loss, other.loss, t)!,
      neutral: Color.lerp(neutral, other.neutral, t)!,
      chart: t < 0.5 ? chart : other.chart,
    );
  }
}

/// Mũi tên đi kèm một số tiền có dấu: lên, xuống hoặc ngang.
/// Luôn hiện cùng màu để không phân biệt lãi/lỗ chỉ bằng màu.
IconData trendIcon(int amount) {
  if (amount == 0) return Icons.trending_flat_rounded;
  return amount > 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded;
}
