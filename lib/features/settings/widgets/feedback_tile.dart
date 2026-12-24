import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_links.dart';
import '../../../core/constants/app_version.dart';
import '../../../l10n/l10n.dart';

/// Địa chỉ `mailto:` mở sẵn một thư góp ý.
/// Tự mã hóa vì `Uri(queryParameters:)` đổi dấu cách thành dấu "+",
/// và ứng dụng email sẽ hiện nguyên dấu "+" đó.
Uri feedbackMailUri({required String device}) {
  String line(String key, String text) => '$key=${Uri.encodeComponent(text)}';
  final subject = t.feedbackMailSubject(appVersionLabel);
  final body = t
      .feedbackMailBody(appVersionLabel, device)
      .replaceAll('\n', '\r\n');
  return Uri.parse(
    'mailto:${AppLinks.contactEmail}'
    '?${line('subject', subject)}&${line('body', body)}',
  );
}

/// Dòng "Gửi góp ý" trong Cài đặt: mở ứng dụng email với thư soạn sẵn kèm
/// phiên bản app và máy. Người dùng xem, sửa rồi tự bấm gửi.
class FeedbackTile extends StatelessWidget {
  const FeedbackTile({super.key});

  Future<void> _open(BuildContext context) async {
    HapticFeedback.selectionClick();
    final messenger = ScaffoldMessenger.of(context);
    final uri = feedbackMailUri(
      device: '${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
    );
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (opened) return;
    // Máy không có ứng dụng email: cho chép địa chỉ để gửi bằng cách khác.
    messenger.showSnackBar(
      SnackBar(
        content: Text(t.noMailApp(AppLinks.contactEmail)),
        persist: false,
        action: SnackBarAction(
          label: t.copy,
          onPressed: () => Clipboard.setData(
            const ClipboardData(text: AppLinks.contactEmail),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.rate_review_outlined),
      title: Text(t.sendFeedback),
      subtitle: Text(t.sendFeedbackSubtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => _open(context),
    );
  }
}
