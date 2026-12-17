import 'dart:io';

import 'package:finvault_mobile/core/constants/app_version.dart';
import 'package:finvault_mobile/features/settings/widgets/feedback_tile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('appVersion giống version trong pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(
      r'^version:\s*(\S+)',
      multiLine: true,
    ).firstMatch(pubspec)!.group(1);
    expect(
      appVersion,
      version,
      reason: 'Sửa lib/core/constants/app_version.dart cho khớp pubspec.yaml',
    );
  });

  test('thư góp ý có phiên bản, máy và không lẫn dấu +', () {
    final uri = feedbackMailUri(device: 'android 16 & more');
    expect(uri.scheme, 'mailto');
    expect(uri.path, 'finvault.app.vn@gmail.com');
    expect(uri.query, isNot(contains('+')));
    expect(uri.queryParameters['subject'], contains(appVersionLabel));
    expect(uri.queryParameters['body'], contains('android 16 & more'));
    expect(uri.queryParameters['body'], contains(appVersionLabel));
  });
}
