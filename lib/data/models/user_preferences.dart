import 'asset.dart';

/// Giao diện người dùng chọn.
enum ThemePreference {
  system('Theo điện thoại'),
  light('Sáng'),
  dark('Tối');

  const ThemePreference(this.label);

  final String label;
}

/// Cài đặt riêng của người dùng, lưu tại `users/{uid}/settings/preferences`.
class UserPreferences {
  const UserPreferences({
    this.theme = ThemePreference.system,
    this.targetAllocation = const {},
  });

  final ThemePreference theme;

  /// Tỷ trọng mong muốn của từng loại tài sản, tính bằng % (tổng 100).
  /// Rỗng là chưa đặt.
  final Map<AssetType, int> targetAllocation;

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
      targetAllocation: targets,
    );
  }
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
