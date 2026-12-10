import 'model_utils.dart';
import '../../l10n/l10n.dart';

/// Loại tài sản, dùng để phân loại tài sản.
enum AssetType {
  cash,
  savings,
  gold,
  stock,
  crypto,
  realEstate,
  other;

  /// Tên hiển thị theo ngôn ngữ đang dùng.
  String get label => switch (this) {
    AssetType.cash => t.assetType_cash,
    AssetType.savings => t.assetType_savings,
    AssetType.gold => t.assetType_gold,
    AssetType.stock => t.assetType_stock,
    AssetType.crypto => t.assetType_crypto,
    AssetType.realEstate => t.assetType_realEstate,
    AssetType.other => t.assetType_other,
  };
}

/// Một khoản tài sản tích lũy. Giá trị tính bằng đồng (VND), số nguyên.
class Asset {
  const Asset({
    required this.id,
    required this.name,
    required this.type,
    required this.value,
    required this.updatedAt,
    this.note = '',
  });

  final String id;
  final String name;
  final AssetType type;
  final int value;
  final DateTime updatedAt;
  final String note;

  /// Đọc từ document `users/{uid}/assets/{id}`.
  factory Asset.fromMap(String id, Map<String, dynamic> map) {
    return Asset(
      id: id,
      name: readString(map['name']),
      type: AssetType.values.asNameMap()[map['type']] ?? AssetType.other,
      value: readInt(map['value']),
      updatedAt: readDate(map['updatedAt']),
      note: readString(map['note']),
    );
  }

  /// Dữ liệu ghi lên Firestore (không gồm [id], vì id là tên document).
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'type': type.name,
      'value': value,
      'note': note,
      'updatedAt': updatedAt,
    };
  }

  Asset copyWith({
    String? id,
    String? name,
    AssetType? type,
    int? value,
    DateTime? updatedAt,
    String? note,
  }) {
    return Asset(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
      note: note ?? this.note,
    );
  }
}

/// Tổng giá trị các tài sản.
int totalValue(List<Asset> assets) {
  var sum = 0;
  for (final asset in assets) {
    sum += asset.value;
  }
  return sum;
}

/// Cộng giá trị theo từng loại, sắp xếp loại có giá trị lớn nhất lên đầu.
/// Loại nào không có tài sản thì không xuất hiện.
List<MapEntry<AssetType, int>> allocationByType(List<Asset> assets) {
  final sums = <AssetType, int>{};
  for (final asset in assets) {
    sums[asset.type] = (sums[asset.type] ?? 0) + asset.value;
  }
  final entries = sums.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return entries;
}
