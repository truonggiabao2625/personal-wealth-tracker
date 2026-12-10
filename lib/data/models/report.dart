import 'asset.dart';
import 'asset_transaction.dart';
import 'model_utils.dart';

/// Tổng tài sản ghi lại vào một ngày, đọc từ `users/{uid}/netWorth/{ngày}`.
class NetWorthPoint {
  const NetWorthPoint({required this.date, required this.total});

  final DateTime date;
  final int total;

  factory NetWorthPoint.fromMap(Map<String, dynamic> map) {
    final date = readDate(map['date']);
    return NetWorthPoint(
      date: DateTime(date.year, date.month, date.day),
      total: readInt(map['total']),
    );
  }
}

/// Chuỗi tổng tài sản mỗi ngày trong [days] ngày gần nhất (tính cả hôm nay),
/// dùng để vẽ biểu đồ tăng trưởng.
///
/// Ngày nào không có bản ghi thì lấy giá trị của ngày gần nhất trước đó.
/// Hôm nay luôn dùng [currentTotal] (giá trị đang hiện trên màn hình).
/// Các ngày trước bản ghi đầu tiên bị bỏ đi, nên chuỗi có thể ngắn hơn
/// [days] với người mới dùng.
List<NetWorthPoint> growthSeries(
  List<NetWorthPoint> history,
  DateTime now,
  int days, {
  required int currentTotal,
}) {
  final sorted = [...history]..sort((a, b) => a.date.compareTo(b.date));
  final today = DateTime(now.year, now.month, now.day);
  final start = DateTime(today.year, today.month, today.day - (days - 1));

  // Giá trị ngay trước ngày bắt đầu (nếu có) để nối liền đầu biểu đồ.
  int? last;
  var i = 0;
  while (i < sorted.length && sorted[i].date.isBefore(start)) {
    last = sorted[i].total;
    i++;
  }

  final result = <NetWorthPoint>[];
  for (var d = 0; d < days; d++) {
    final day = DateTime(start.year, start.month, start.day + d);
    while (i < sorted.length && !sorted[i].date.isAfter(day)) {
      last = sorted[i].total;
      i++;
    }
    final isToday = d == days - 1;
    if (isToday) {
      result.add(NetWorthPoint(date: day, total: currentTotal));
    } else if (last != null) {
      result.add(NetWorthPoint(date: day, total: last));
    }
  }
  return result;
}

/// Lãi/lỗ của một tài sản.
class AssetProfit {
  const AssetProfit({required this.asset, required this.profit});

  final Asset asset;

  /// Tổng các lần điều chỉnh giá: phần tăng/giảm do thị trường,
  /// không tính tiền tự nạp/rút.
  final int profit;

  /// Tiền gốc = giá trị hiện tại trừ phần lãi/lỗ.
  int get invested => asset.value - profit;

  /// Tỷ lệ lãi/lỗ so với tiền gốc, vd. 0.12 là +12%.
  /// null khi tiền gốc không dương (không tính được %).
  double? get rate => invested > 0 ? profit / invested : null;
}

/// Lãi/lỗ từng tài sản, lãi nhiều nhất lên đầu, lỗ nhiều nhất cuối cùng.
List<AssetProfit> profitByAsset(
  List<Asset> assets,
  List<AssetTransaction> transactions,
) {
  final sums = <String, int>{};
  for (final t in transactions) {
    if (t.type == TransactionType.adjust) {
      sums[t.assetId] = (sums[t.assetId] ?? 0) + t.amount;
    }
  }
  final result = [
    for (final asset in assets)
      AssetProfit(asset: asset, profit: sums[asset.id] ?? 0),
  ]..sort((a, b) => b.profit.compareTo(a.profit));
  return result;
}

/// Tổng tiền vào, tiền ra và chênh lệch giá trong một tháng.
class MonthSummary {
  const MonthSummary({
    required this.month,
    this.inflow = 0,
    this.outflow = 0,
    this.priceChange = 0,
  });

  /// Ngày 1 của tháng.
  final DateTime month;

  /// Tổng tiền nạp thêm.
  final int inflow;

  /// Tổng tiền rút ra (số dương).
  final int outflow;

  /// Tổng điều chỉnh giá (có dấu).
  final int priceChange;

  /// Tiền vào trừ tiền ra.
  int get netFlow => inflow - outflow;

  /// Tài sản tăng/giảm trong tháng: dòng tiền cộng chênh lệch giá.
  int get totalChange => netFlow + priceChange;

  MonthSummary _add(AssetTransaction t) {
    switch (t.type) {
      case TransactionType.deposit:
        return MonthSummary(
          month: month,
          inflow: inflow + t.amount,
          outflow: outflow,
          priceChange: priceChange,
        );
      case TransactionType.withdraw:
        return MonthSummary(
          month: month,
          inflow: inflow,
          outflow: outflow + t.amount,
          priceChange: priceChange,
        );
      case TransactionType.adjust:
        return MonthSummary(
          month: month,
          inflow: inflow,
          outflow: outflow,
          priceChange: priceChange + t.amount,
        );
    }
  }
}

/// Thống kê [months] tháng gần nhất, tháng cũ nhất đứng đầu, tháng này ở cuối.
/// Tháng không có giao dịch vẫn có mặt với số 0.
List<MonthSummary> monthlySummaries(
  List<AssetTransaction> transactions,
  DateTime now, {
  int months = 6,
}) {
  final result = [
    for (var i = months - 1; i >= 0; i--)
      MonthSummary(month: DateTime(now.year, now.month - i)),
  ];
  for (final t in transactions) {
    for (var i = 0; i < result.length; i++) {
      final m = result[i].month;
      if (t.date.year == m.year && t.date.month == m.month) {
        result[i] = result[i]._add(t);
        break;
      }
    }
  }
  return result;
}

/// Giá trị một tài sản qua từng giao dịch, cũ nhất lên đầu, điểm cuối là
/// giá trị hiện tại. Điểm đầu là giá trị trước giao dịch đầu tiên
/// (giá trị lúc tạo tài sản). Không có giao dịch thì chỉ có một điểm.
List<NetWorthPoint> assetValueHistory(
  Asset asset,
  List<AssetTransaction> transactions,
) {
  final own = transactions.where((t) => t.assetId == asset.id).toList()
    ..sort((a, b) => a.date.compareTo(b.date));
  if (own.isEmpty) {
    return [NetWorthPoint(date: asset.updatedAt, total: asset.value)];
  }

  var value = asset.value;
  for (final t in own) {
    value -= t.signedAmount;
  }
  final result = [NetWorthPoint(date: own.first.date, total: value)];
  for (final t in own) {
    value += t.signedAmount;
    result.add(NetWorthPoint(date: t.date, total: value));
  }
  return result;
}
