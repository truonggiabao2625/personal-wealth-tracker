import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';

import '../../l10n/l10n.dart';

/// Số ngày chờ trước khi mời lại cùng một bản mà người dùng đã bỏ qua.
const _askAgainAfter = Duration(days: 3);

/// Có nên mời cập nhật lên bản [version] không.
///
/// [lastAsked] là nội dung đã ghi ở lần mời trước, dạng
/// `<số bản>|<thời điểm, mili giây>`; null nếu chưa mời lần nào.
bool shouldAskUpdate(int version, String? lastAsked, DateTime now) {
  final parts = lastAsked?.split('|');
  if (parts == null || parts.length != 2) return true;
  final askedVersion = int.tryParse(parts[0]);
  final askedAt = int.tryParse(parts[1]);
  if (askedVersion != version || askedAt == null) return true;
  final waited = now.difference(DateTime.fromMillisecondsSinceEpoch(askedAt));
  // Âm khi người dùng chỉnh lùi đồng hồ: cứ mời lại.
  return waited.isNegative || waited >= _askAgainAfter;
}

/// Báo có bản mới trên Google Play khi mở app.
///
/// Play tự biết bản mới nhất và tự hiện hộp thoại mời cập nhật. Người dùng
/// đồng ý thì bản mới tải ngầm, tải xong app mời khởi động lại để cài.
/// Chỉ chạy với app cài từ Play; cài bằng APK hay `flutter run` thì bỏ qua.
class UpdateService {
  /// Gắn vào `MaterialApp` để hiện thông báo ở bất kỳ màn nào.
  final messengerKey = GlobalKey<ScaffoldMessengerState>();

  /// Gọi một lần, sau khi app đã hiện khung hình đầu tiên.
  Future<void> check() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final info = await InAppUpdate.checkForUpdate();
      // Lần trước đã tải xong nhưng chưa khởi động lại.
      if (info.installStatus == InstallStatus.downloaded) {
        _offerRestart();
        return;
      }
      final version = info.availableVersionCode;
      if (info.updateAvailability != UpdateAvailability.updateAvailable ||
          !info.flexibleUpdateAllowed ||
          version == null) {
        return;
      }

      final now = DateTime.now();
      if (!shouldAskUpdate(version, await _readLastAsked(), now)) return;
      await _lastAskedFile.writeAsString(
        '$version|${now.millisecondsSinceEpoch}',
      );

      // Chờ tới khi tải xong, hoặc người dùng từ chối.
      final result = await InAppUpdate.startFlexibleUpdate();
      if (result == AppUpdateResult.success) _offerRestart();
    } catch (e) {
      // Không kiểm tra được thì thôi, không làm phiền người dùng.
      debugPrint('Không kiểm tra được bản cập nhật: $e');
    }
  }

  /// Không giữ thông báo mãi, vì nó sẽ chặn các thông báo khác của app.
  /// Lỡ bỏ qua thì lần mở app sau sẽ hiện lại.
  void _offerRestart() {
    messengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(t.updateReady),
        duration: const Duration(seconds: 15),
        persist: false,
        action: SnackBarAction(label: t.restartApp, onPressed: _install),
      ),
    );
  }

  Future<void> _install() async {
    try {
      await InAppUpdate.completeFlexibleUpdate();
    } catch (e) {
      debugPrint('Không cài được bản cập nhật: $e');
    }
  }

  // Nằm trong bộ nhớ đệm của app: bị xóa thì chỉ mời lại sớm hơn.
  File get _lastAskedFile =>
      File('${Directory.systemTemp.path}/last_update_prompt');

  Future<String?> _readLastAsked() async {
    final file = _lastAskedFile;
    return await file.exists() ? file.readAsString() : null;
  }
}

final updateService = UpdateService();
