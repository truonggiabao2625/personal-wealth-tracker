/// Loại tài sản (CN13 – phân loại tài sản).
enum AssetType {
  cash('Tiền mặt'),
  savings('Tiết kiệm'),
  gold('Vàng'),
  stock('Chứng khoán'),
  crypto('Tiền số'),
  realEstate('Bất động sản'),
  other('Khác');

  const AssetType(this.label);

  /// Tên hiển thị tiếng Việt.
  final String label;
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
