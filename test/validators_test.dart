import 'package:finvault_mobile/features/auth/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('validateName', () {
    test('rỗng hoặc chỉ có khoảng trắng thì báo lỗi', () {
      expect(validateName(null), isNotNull);
      expect(validateName('   '), isNotNull);
    });
    test('có họ tên thì hợp lệ', () {
      expect(validateName('Nguyễn Văn A'), isNull);
    });
  });

  group('validateEmail', () {
    test('rỗng thì báo lỗi', () {
      expect(validateEmail(null), 'Vui lòng nhập email');
      expect(validateEmail(''), 'Vui lòng nhập email');
    });
    test('sai định dạng thì báo lỗi', () {
      expect(validateEmail('abc'), 'Email không hợp lệ');
      expect(validateEmail('abc@'), 'Email không hợp lệ');
      expect(validateEmail('abc@gmail'), 'Email không hợp lệ');
      expect(validateEmail('a b@gmail.com'), 'Email không hợp lệ');
    });
    test('đúng định dạng thì hợp lệ (bỏ qua khoảng trắng hai đầu)', () {
      expect(validateEmail('sv@gmail.com'), isNull);
      expect(validateEmail('  sv@gmail.com  '), isNull);
    });
  });

  group('validatePassword', () {
    test('rỗng thì báo lỗi', () {
      expect(validatePassword(''), 'Vui lòng nhập mật khẩu');
    });
    test('5 ký tự thì quá ngắn', () {
      expect(validatePassword('12345'), 'Mật khẩu phải có ít nhất 6 ký tự');
    });
    test('6 ký tự thì hợp lệ', () {
      expect(validatePassword('123456'), isNull);
    });
  });

  group('validateConfirmPassword', () {
    test('rỗng thì báo lỗi', () {
      expect(validateConfirmPassword('', '123456'),
          'Vui lòng nhập lại mật khẩu');
    });
    test('không khớp thì báo lỗi', () {
      expect(validateConfirmPassword('1234567', '123456'),
          'Mật khẩu nhập lại không khớp');
    });
    test('khớp thì hợp lệ', () {
      expect(validateConfirmPassword('123456', '123456'), isNull);
    });
  });
}
