import 'market.dart';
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

/// Loại vàng và số chỉ của một tài sản vàng, để tính lại giá trị theo giá
/// hôm nay mà không phải nhập lại.
class GoldHolding {
  const GoldHolding({
    required this.code,
    required this.chi,
    required this.baseValue,
  });

  /// Mã loại vàng, xem [goldNames].
  final String code;

  /// Số chỉ (10 chỉ = 1 lượng).
  final double chi;

  /// Giá trị tài sản lúc tính theo số chỉ này. Giá trị tài sản khác số này
  /// nghĩa là đã nạp, rút hoặc sửa tay sau đó, nên [chi] có thể không còn đúng.
  final int baseValue;

  GoldHolding withBaseValue(int value) =>
      GoldHolding(code: code, chi: chi, baseValue: value);

  /// Đọc từ Firestore; thiếu hoặc sai dữ liệu thì trả null.
  static GoldHolding? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final code = raw['code'];
    final chi = raw['chi'];
    if (code is! String || code.isEmpty || chi is! num || chi <= 0) return null;
    return GoldHolding(
      code: code,
      chi: chi.toDouble(),
      baseValue: readInt(raw['baseValue']),
    );
  }

  Map<String, dynamic> toMap() => {
    'code': code,
    'chi': chi,
    'baseValue': baseValue,
  };

  /// Số chỉ để hiển thị và nhập: 5.0 -> "5", 2.5 -> "2,5".
  String get chiText {
    final text = chi == chi.roundToDouble() ? chi.toStringAsFixed(0) : '$chi';
    return t.localeName == 'vi' ? text.replaceAll('.', ',') : text;
  }

  /// Vd. "2,5 chỉ · Nhẫn SJC 9999".
  String get label => '$chiText ${t.chiUnit} · ${goldCodeName(code)}';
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
    this.gold,
  });

  final String id;
  final String name;
  final AssetType type;
  final int value;
  final DateTime updatedAt;
  final String note;

  /// Số lượng vàng; null nếu không phải vàng hoặc chưa nhập.
  final GoldHolding? gold;

  /// Đọc từ document `users/{uid}/assets/{id}`.
  factory Asset.fromMap(String id, Map<String, dynamic> map) {
    return Asset(
      id: id,
      name: readString(map['name']),
      type: AssetType.values.asNameMap()[map['type']] ?? AssetType.other,
      value: readInt(map['value']),
      updatedAt: readDate(map['updatedAt']),
      note: readString(map['note']),
      gold: GoldHolding.fromMap(map['gold']),
    );
  }

  /// Dữ liệu ghi lên Firestore (không gồm [id], vì id là tên document).
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'type': type.name,
      'value': value,
      'note': note,
      'gold': gold?.toMap(),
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
    // Hàm để phân biệt "không đổi" với "bỏ số lượng" (trả về null).
    GoldHolding? Function()? gold,
  }) {
    return Asset(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
      note: note ?? this.note,
      gold: gold == null ? this.gold : gold(),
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
