import 'package:finvault_mobile/data/models/asset.dart';
import 'package:finvault_mobile/data/models/asset_transaction.dart';
import 'package:finvault_mobile/data/models/csv_export.dart';
import 'package:finvault_mobile/data/models/goal.dart';
import 'package:finvault_mobile/data/models/market.dart';
import 'package:finvault_mobile/data/models/user_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('vi_VN'));

  group('parseGoldBoard', () {
    const body = '''
{"success":true,"timestamp":1796905803,"prices":{
 "XAUUSD":{"name":"World","buy":3787.15,"sell":3787.79,"currency":"USD"},
 "SJL1L10":{"name":"SJC 9999","buy":132500000,"sell":136500000},
 "DOHNL":{"name":"DOJI","buy":"x","sell":1},
 "LA":{"name":"Lạ","buy":1,"sell":2}}}''';

    test('giữ loại đã biết, bỏ mục sai và lạ', () {
      final board = parseGoldBoard(body);
      expect(board.items.map((g) => g.code), ['SJL1L10']);
      expect(board.items.single.name, 'Vàng miếng SJC');
      expect(board.items.single.buy, 132500000);
      expect(board.world!.sell, 3787.79);
      expect(board.updatedAt, isNotNull);
    });

    test('giá trị theo chỉ: 1 lượng = 10 chỉ', () {
      const g = GoldPrice(code: 'x', name: 'x', buy: 132500000, sell: 1);
      expect(g.valueOfChi(1), 13250000);
      expect(g.valueOfChi(2.5), 33125000);
    });

    test('JSON sai thì báo lỗi', () {
      expect(() => parseGoldBoard('{"a":1}'), throwsFormatException);
      expect(() => parseGoldBoard('<html>'), throwsFormatException);
    });
  });

  group('parseVcbRates', () {
    const body = '''
<ExrateList>
  <DateTime>12/10/2026 7:16:56 PM</DateTime>
  <Exrate CurrencyCode="JPY" CurrencyName="YEN" Buy="165.1" Transfer="166.77" Sell="175.4" />
  <Exrate CurrencyCode="USD" CurrencyName="US DOLLAR" Buy="26,100.00" Transfer="26,130.00" Sell="26,400.00" />
  <Exrate CurrencyCode="DKK" CurrencyName="KRONE" Buy="-" Transfer="3,708.88" Sell="3,850.77" />
  <Exrate CurrencyCode="KRW" CurrencyName="WON" Buy="-" Transfer="17.5" Sell="19.1" />
</ExrateList>''';

    test('đọc số có dấu phẩy, "-" là không có, theo thứ tự của app', () {
      final board = parseVcbRates(body);
      expect(board.items.map((r) => r.code), ['USD', 'JPY', 'KRW']);
      final usd = board.items.first;
      expect(usd.transfer, 26130);
      expect(usd.toVnd(100), 2613000);
      expect(board.items.last.buy, isNull);
      expect(board.updatedAt, DateTime(2026, 12, 10, 19, 16));
    });

    test('không có tỷ giá nào thì báo lỗi', () {
      expect(() => parseVcbRates('<html></html>'), throwsFormatException);
    });
  });

  test('đọc số ngoại tệ: dấu chấm và dấu phẩy đều dùng được', () {
    const cases = {
      '100': 100.0,
      '1.5': 1.5,
      '1,5': 1.5,
      '1.50': 1.5,
      '1.000': 1000.0,
      '1,000': 1000.0,
      '1.234,56': 1234.56,
      '1,234.56': 1234.56,
      '1.000.000': 1000000.0,
      // Đang gõ dở vẫn tính được.
      '12.': 12.0,
      '': null,
    };
    cases.forEach((text, value) {
      expect(parseCurrencyAmount(text), value, reason: '"$text"');
    });
  });

  group('MonthlyReminder', () {
    test('lần nhắc kế tiếp', () {
      const r = MonthlyReminder(day: 5, hour: 20);
      expect(r.nextAfter(DateTime(2026, 12, 1)), DateTime(2026, 12, 5, 20));
      expect(r.nextAfter(DateTime(2026, 12, 5, 20)), DateTime(2027, 1, 5, 20));
      expect(r.nextAfter(DateTime(2026, 12, 20)), DateTime(2027, 1, 5, 20));
      expect(r.label, 'Ngày 5 hằng tháng, 20:00');
    });

    test('đọc từ Firestore, dữ liệu sai là tắt', () {
      expect(
        UserPreferences.fromMap({
          'reminder': {'day': 3, 'hour': 7, 'minute': 30},
        }).reminder,
        const MonthlyReminder(day: 3, hour: 7, minute: 30),
      );
      expect(UserPreferences.fromMap({'reminder': null}).reminder, isNull);
      expect(
        MonthlyReminder.fromMap({'day': 31, 'hour': 7, 'minute': 0}),
        isNull,
      );
      expect(const MonthlyReminder(day: 9).toMap(), {
        'day': 9,
        'hour': 20,
        'minute': 0,
      });
    });
  });

  group('CSV', () {
    test('bọc ô có dấu phẩy, ngoặc kép, xuống dòng', () {
      expect(csvCell('abc'), 'abc');
      expect(csvCell('a,b'), '"a,b"');
      expect(csvCell('nói "hay"'), '"nói ""hay"""');
      expect(csvCell('a\nb'), '"a\nb"');
      expect(csvCell(null), '');
    });

    test('tài sản, giao dịch, mục tiêu', () {
      final assets = [
        Asset(
          id: 'a',
          name: 'Vàng, SJC',
          type: AssetType.gold,
          value: 4500000,
          updatedAt: DateTime(2026, 12, 1, 9, 5),
        ),
      ];
      final csv = assetsCsv(assets);
      expect(csv.startsWith('﻿Tên,Loại,'), isTrue);
      expect(csv, contains('"Vàng, SJC",Vàng,4500000,01/12/2026 09:05,'));

      final tx = transactionsCsv([
        AssetTransaction(
          id: '1',
          assetId: 'a',
          assetName: 'SJC',
          type: TransactionType.withdraw,
          amount: 500,
          date: DateTime(2026, 1, 2),
        ),
        AssetTransaction(
          id: '2',
          assetId: 'a',
          assetName: 'SJC',
          type: TransactionType.deposit,
          amount: 900,
          date: DateTime(2026, 3, 4),
        ),
      ]).split('\r\n');
      expect(tx[1], '04/03/2026,SJC,Nạp thêm,900,900,');
      expect(tx[2], '02/01/2026,SJC,Rút ra,500,-500,');

      final goals = goalsCsv([
        const Goal(id: 'g', name: 'Xe', target: 200, saved: 50),
      ]);
      expect(goals, contains('Xe,200,50,25,'));
    });
  });
}
