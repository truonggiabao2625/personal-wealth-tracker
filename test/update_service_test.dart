import 'package:finvault_mobile/core/update/update_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 16, 9);
  String asked(int version, Duration ago) =>
      '$version|${now.subtract(ago).millisecondsSinceEpoch}';

  test('chưa mời lần nào hoặc dữ liệu hỏng thì mời', () {
    expect(shouldAskUpdate(5, null, now), isTrue);
    expect(shouldAskUpdate(5, 'hỏng', now), isTrue);
    expect(shouldAskUpdate(5, '5|x', now), isTrue);
  });

  test('cùng một bản thì chờ đủ 3 ngày mới mời lại', () {
    expect(shouldAskUpdate(5, asked(5, const Duration(days: 2)), now), isFalse);
    expect(shouldAskUpdate(5, asked(5, const Duration(days: 3)), now), isTrue);
  });

  test('có bản mới hơn thì mời ngay', () {
    expect(shouldAskUpdate(6, asked(5, const Duration(hours: 1)), now), isTrue);
  });

  test('đồng hồ bị chỉnh lùi thì vẫn mời', () {
    expect(shouldAskUpdate(5, asked(5, const Duration(days: -9)), now), isTrue);
  });
}
