import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Mở một trang web trong trình duyệt gọn ngay trong app
/// (Chrome Custom Tabs). Không mở được thì báo bằng SnackBar.
Future<void> openLink(BuildContext context, String url) async {
  final messenger = ScaffoldMessenger.of(context);
  var opened = false;
  try {
    opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.inAppBrowserView,
    );
  } catch (_) {
    opened = false;
  }
  if (!opened) {
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Không mở được trang. Kiểm tra trình duyệt trên máy.'),
      ),
    );
  }
}
