import 'dart:convert';

import '../../l10n/l10n.dart';

/// Giá một loại vàng trong nước, tính bằng đồng cho mỗi lượng (10 chỉ).
class GoldPrice {
  const GoldPrice({
    required this.code,
    required this.name,
    required this.buy,
    required this.sell,
  });

  final String code;
  final String name;

  /// Giá cửa hàng mua vào (giá bạn bán được).
  final int buy;

  /// Giá cửa hàng bán ra (giá bạn phải trả).
  final int sell;

  /// Giá trị [chi] chỉ vàng nếu bán lại theo giá mua vào.
  int valueOfChi(double chi) => (buy * chi / 10).round();
}

/// Giá vàng thế giới, USD mỗi ounce.
class WorldGoldPrice {
  const WorldGoldPrice({required this.buy, required this.sell});

  final double buy;
  final double sell;
}

/// Bảng giá vàng tại một thời điểm.
class GoldBoard {
  const GoldBoard({required this.items, this.world, this.updatedAt});

  final List<GoldPrice> items;

  /// Giá của loại vàng [code]; null nếu nguồn giá hiện không có.
  GoldPrice? priceOf(String code) {
    for (final item in items) {
      if (item.code == code) return item;
    }
    return null;
  }

  final WorldGoldPrice? world;
  final DateTime? updatedAt;
}

/// Các loại vàng hiển thị trong app (theo thứ tự), mã của vang.today.
const goldNames = {
  'SJL1L10': 'Vàng miếng SJC',
  'SJ9999': 'Nhẫn SJC 9999',
  'DOHCML': 'DOJI TP.HCM',
  'DOHNL': 'DOJI Hà Nội',
  'PQHNVM': 'PNJ',
  'BTSJC': 'Bảo Tín Minh Châu (SJC)',
  'BT9999NTT': 'Bảo Tín Minh Châu 9999',
};

/// Tên loại vàng theo ngôn ngữ đang dùng; tên thương hiệu giữ nguyên.
String goldName(GoldPrice gold) => goldCodeName(gold.code);

/// Như [goldName] khi chỉ có mã; mã lạ thì hiện chính mã đó.
String goldCodeName(String code) => switch (code) {
  'SJL1L10' => t.goldSjcBar,
  'SJ9999' => t.goldSjcRing,
  'DOHCML' => t.goldDojiHcm,
  'DOHNL' => t.goldDojiHn,
  _ => goldNames[code] ?? code,
};

/// Tên ngoại tệ theo ngôn ngữ đang dùng.
String currencyName(ExchangeRate rate) => switch (rate.code) {
  'USD' => t.curUSD,
  'EUR' => t.curEUR,
  'JPY' => t.curJPY,
  'CNY' => t.curCNY,
  'KRW' => t.curKRW,
  'GBP' => t.curGBP,
  'AUD' => t.curAUD,
  'SGD' => t.curSGD,
  'THB' => t.curTHB,
  _ => rate.name,
};

/// Đọc JSON từ `https://www.vang.today/api/prices`.
/// Chỉ giữ các loại trong [goldNames]; bỏ qua mục thiếu hoặc sai dữ liệu.
GoldBoard parseGoldBoard(String body) {
  final data = jsonDecode(body);
  if (data is! Map || data['prices'] is! Map) {
    throw const FormatException('Dữ liệu giá vàng không hợp lệ');
  }
  final prices = data['prices'] as Map;
  final items = <GoldPrice>[];
  for (final entry in goldNames.entries) {
    final p = prices[entry.key];
    if (p is! Map) continue;
    final buy = p['buy'];
    final sell = p['sell'];
    if (buy is! num || sell is! num || buy <= 0 || sell <= 0) continue;
    items.add(
      GoldPrice(
        code: entry.key,
        name: entry.value,
        buy: buy.round(),
        sell: sell.round(),
      ),
    );
  }
  WorldGoldPrice? world;
  final w = prices['XAUUSD'];
  if (w is Map && w['buy'] is num && w['sell'] is num) {
    world = WorldGoldPrice(
      buy: (w['buy'] as num).toDouble(),
      sell: (w['sell'] as num).toDouble(),
    );
  }
  final ts = data['timestamp'];
  return GoldBoard(
    items: items,
    world: world,
    updatedAt: ts is num
        ? DateTime.fromMillisecondsSinceEpoch(ts.toInt() * 1000)
        : null,
  );
}

/// Tỷ giá một ngoại tệ so với đồng (Vietcombank).
class ExchangeRate {
  const ExchangeRate({
    required this.code,
    required this.name,
    this.buy,
    this.transfer,
    this.sell,
  });

  final String code;
  final String name;

  /// Mua tiền mặt; null nếu ngân hàng không mua.
  final double? buy;

  /// Mua chuyển khoản.
  final double? transfer;

  /// Bán ra.
  final double? sell;

  /// Đổi [amount] ngoại tệ sang đồng theo giá chuyển khoản
  /// (hoặc giá mua nếu không có). null nếu không có giá.
  int? toVnd(double amount) {
    final rate = transfer ?? buy;
    return rate == null ? null : (amount * rate).round();
  }
}

/// Đọc số ngoại tệ người dùng gõ; nhận cả "1.5" lẫn "1,5".
/// Ngoại tệ chỉ có tối đa 2 số lẻ, nên dấu đứng trước đúng 3 chữ số là dấu
/// ngăn hàng nghìn ("1.000" là một nghìn), còn lại là dấu thập phân.
double? parseCurrencyAmount(String text) {
  final withoutGroups = text.replaceAll(RegExp(r'[.,](?=\d{3}(\D|$))'), '');
  return double.tryParse(withoutGroups.replaceAll(',', '.'));
}

/// Bảng tỷ giá tại một thời điểm.
class RateBoard {
  const RateBoard({required this.items, this.updatedAt});

  final List<ExchangeRate> items;
  final DateTime? updatedAt;
}

/// Ngoại tệ hiển thị trong app (theo thứ tự) và tên tiếng Việt.
const currencyNames = {
  'USD': 'Đô la Mỹ',
  'EUR': 'Euro',
  'JPY': 'Yên Nhật',
  'CNY': 'Nhân dân tệ',
  'KRW': 'Won Hàn Quốc',
  'GBP': 'Bảng Anh',
  'AUD': 'Đô la Úc',
  'SGD': 'Đô la Singapore',
  'THB': 'Baht Thái',
};

/// Đọc XML tỷ giá của Vietcombank. Số dạng "26,123.00", "-" là không có.
RateBoard parseVcbRates(String body) {
  final row = RegExp(r'<Exrate\s+([^>]*?)/?>');
  final attr = RegExp(r'(\w+)="([^"]*)"');
  double? number(String? s) {
    if (s == null) return null;
    final v = double.tryParse(s.replaceAll(',', '').trim());
    return v == null || v <= 0 ? null : v;
  }

  final found = <String, ExchangeRate>{};
  for (final m in row.allMatches(body)) {
    final a = {
      for (final x in attr.allMatches(m.group(1)!)) x.group(1)!: x.group(2)!,
    };
    final code = a['CurrencyCode']?.trim();
    if (code == null || !currencyNames.containsKey(code)) continue;
    found[code] = ExchangeRate(
      code: code,
      name: currencyNames[code]!,
      buy: number(a['Buy']),
      transfer: number(a['Transfer']),
      sell: number(a['Sell']),
    );
  }
  if (found.isEmpty) {
    throw const FormatException('Dữ liệu tỷ giá không hợp lệ');
  }

  DateTime? time;
  final t = RegExp(
    r'<DateTime>\s*(\d+)/(\d+)/(\d{4})\s+(\d+):(\d+):(\d+)\s*(AM|PM)',
  ).firstMatch(body);
  if (t != null) {
    // Vietcombank ghi tháng/ngày/năm, giờ 12h.
    var hour = int.parse(t.group(4)!) % 12;
    if (t.group(7) == 'PM') hour += 12;
    time = DateTime(
      int.parse(t.group(3)!),
      int.parse(t.group(1)!),
      int.parse(t.group(2)!),
      hour,
      int.parse(t.group(5)!),
    );
  }
  return RateBoard(
    items: [
      for (final code in currencyNames.keys)
        if (found[code] != null) found[code]!,
    ],
    updatedAt: time,
  );
}
