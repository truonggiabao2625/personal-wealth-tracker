import '../../l10n/l10n.dart';
import 'asset.dart';

/// Giao diện người dùng chọn.
enum ThemePreference {
  system,
  light,
  dark;

  String get label => switch (this) {
    ThemePreference.system => t.themeSystem,
    ThemePreference.light => t.themeLight,
    ThemePreference.dark => t.themeDark,
  };
}

/// Ngôn ngữ người dùng chọn.
enum AppLanguage {
  system,
  vi,
  en;

  /// Tên ngôn ngữ viết bằng chính ngôn ngữ đó, để ai cũng đọc được.
  String get label => switch (this) {
    AppLanguage.system => t.languageSystem,
    AppLanguage.vi => 'Tiếng Việt',
    AppLanguage.en => 'English',
  };
}

/// Cài đặt riêng của người dùng, lưu tại `users/{uid}/settings/preferences`.
class UserPreferences {
  const UserPreferences({
    this.theme = ThemePreference.system,
    this.language = AppLanguage.system,
    this.targetAllocation = const {},
    this.reminder,
  });

  final ThemePreference theme;
  final AppLanguage language;

  /// Tỷ trọng mong muốn của từng loại tài sản, tính bằng % (tổng 100).
  /// Rỗng là chưa đặt.
  final Map<AssetType, int> targetAllocation;

  /// Lịch nhắc tích lũy hằng tháng; null là tắt.
  final MonthlyReminder? reminder;

  factory UserPreferences.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const UserPreferences();
    final targets = <AssetType, int>{};
    final raw = map['targetAllocation'];
    if (raw is Map) {
      final types = AssetType.values.asNameMap();
      raw.forEach((key, value) {
        final type = types[key];
        if (type != null && value is num && value > 0) {
          targets[type] = value.round();
        }
      });
    }
    return UserPreferences(
      theme:
          ThemePreference.values.asNameMap()[map['theme']] ??
          ThemePreference.system,
      language:
          AppLanguage.values.asNameMap()[map['language']] ??
          AppLanguage.system,
      targetAllocation: targets,
      reminder: MonthlyReminder.fromMap(map['reminder']),
    );
  }
}

/// Nhắc tích lũy vào một ngày cố định mỗi tháng.
/// Ngày chỉ từ 1 đến 28 để tháng nào cũng có.
class MonthlyReminder {
  const MonthlyReminder({required this.day, this.hour = 20, this.minute = 0})
    : assert(day >= 1 && day <= 28),
      assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);

  final int day;
  final int hour;
  final int minute;

  /// Đọc từ Firestore; sai hoặc thiếu dữ liệu thì trả null (tắt).
  static MonthlyReminder? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final day = raw['day'];
    final hour = raw['hour'];
    final minute = raw['minute'];
    if (day is! int || day < 1 || day > 28) return null;
    if (hour is! int || hour < 0 || hour > 23) return null;
    if (minute is! int || minute < 0 || minute > 59) return null;
    return MonthlyReminder(day: day, hour: hour, minute: minute);
  }

  Map<String, dynamic> toMap() => {'day': day, 'hour': hour, 'minute': minute};

  /// Vd. "Ngày 5 hằng tháng, 20:00".
  String get label => t.reminderLabel(
    day,
    '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}',
  );

  /// Lần nhắc kế tiếp sau [now] (cùng múi giờ với [now]).
  DateTime nextAfter(DateTime now) {
    DateTime at(int year, int month) => now.isUtc
        ? DateTime.utc(year, month, day, hour, minute)
        : DateTime(year, month, day, hour, minute);
    final thisMonth = at(now.year, now.month);
    return thisMonth.isAfter(now) ? thisMonth : at(now.year, now.month + 1);
  }

  @override
  bool operator ==(Object other) =>
      other is MonthlyReminder &&
      other.day == day &&
      other.hour == hour &&
      other.minute == minute;

  @override
  int get hashCode => Object.hash(day, hour, minute);
}

/// Độ lệch giữa tỷ trọng hiện tại và tỷ trọng mục tiêu của một loại tài sản.
class AllocationDrift {
  const AllocationDrift({
    required this.type,
    required this.currentPercent,
    required this.targetPercent,
  });

  final AssetType type;

  /// Tỷ trọng hiện tại, % (0–100).
  final double currentPercent;

  /// Tỷ trọng mục tiêu, % (0–100).
  final int targetPercent;

  /// Dương là đang nhiều hơn mục tiêu, âm là ít hơn.
  double get diff => currentPercent - targetPercent;

  /// Lệch quá [threshold] điểm % thì cần cân bằng lại.
  bool isOff([double threshold = 5]) => diff.abs() > threshold;
}

/// So tỷ trọng từng loại tài sản với [targets]. Gồm mọi loại có mục tiêu
/// hoặc đang có tài sản; lệch nhiều nhất lên đầu.
/// Trả về rỗng nếu chưa đặt mục tiêu hoặc tổng tài sản không dương.
List<AllocationDrift> allocationDrift(
  List<Asset> assets,
  Map<AssetType, int> targets,
) {
  final total = totalValue(assets);
  if (targets.isEmpty || total <= 0) return const [];
  final sums = {for (final e in allocationByType(assets)) e.key: e.value};
  final types = {...targets.keys, ...sums.keys};
  final result = [
    for (final type in types)
      AllocationDrift(
        type: type,
        currentPercent: (sums[type] ?? 0) * 100 / total,
        targetPercent: targets[type] ?? 0,
      ),
  ]..sort((a, b) => b.diff.abs().compareTo(a.diff.abs()));
  return result;
}
