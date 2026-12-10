import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../data/models/user_preferences.dart';
import '../../data/repositories/preferences_repository.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../l10n/l10n.dart';
import '../l10n/language_controller.dart';

/// Nhắc tích lũy hằng tháng bằng thông báo trên máy.
///
/// Lịch nhắc lưu trong cài đặt của người dùng (Firestore). Khi đăng nhập,
/// dịch vụ đọc lịch đó và hẹn thông báo trên máy này; đăng xuất hoặc tắt
/// nhắc thì hủy. Thông báo được hẹn lặp lại theo ngày và giờ trong tháng,
/// nên không cần mở app mỗi tháng.
class ReminderService {
  static const _id = 1001;
  static NotificationDetails get _details => NotificationDetails(
    android: AndroidNotificationDetails(
      'monthly_reminder',
      t.notifChannelName,
      channelDescription: t.notifChannelDesc,
      icon: '@drawable/ic_launcher_monochrome',
    ),
  );

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  StreamSubscription<Object?>? _authSub;
  StreamSubscription<UserPreferences>? _prefsSub;
  MonthlyReminder? _scheduled;

  /// Lịch nhắc mới nhất đọc được, để hẹn lại khi đổi ngôn ngữ.
  MonthlyReminder? _latest;

  /// Ngôn ngữ của thông báo đã hẹn; đổi ngôn ngữ thì hẹn lại cho đúng chữ.
  String? _scheduledLocale;

  /// Gọi một lần khi mở app (sau khi khởi tạo Firebase).
  Future<void> start() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      tzdata.initializeTimeZones();
      tz.setLocalLocation(_deviceLocation());
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings(
            '@drawable/ic_launcher_monochrome',
          ),
        ),
      );
      _ready = true;
    } catch (e) {
      debugPrint('Không khởi tạo được thông báo: $e');
      return;
    }
    _authSub = authRepository.authStateChanges().listen(_onAuthChanged);
    languageController.addListener(() => _apply(_latest));
  }

  void _onAuthChanged(Object? user) {
    _prefsSub?.cancel();
    _prefsSub = null;
    if (user == null) {
      _apply(_latest = null);
      return;
    }
    _prefsSub = preferencesRepository.watch().listen(
      (prefs) => _apply(_latest = prefs.reminder),
      onError: (_) {},
    );
  }

  /// Xin quyền hiện thông báo (Android 13 trở lên). Trả false nếu bị từ chối.
  Future<bool> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return false;
    if (await android.areNotificationsEnabled() ?? false) return true;
    return await android.requestNotificationsPermission() ?? false;
  }

  Future<void> _apply(MonthlyReminder? reminder) async {
    if (!_ready) return;
    if (reminder == _scheduled && t.localeName == _scheduledLocale) return;
    _scheduled = reminder;
    _scheduledLocale = t.localeName;
    try {
      await _plugin.cancel(id: _id);
      if (reminder == null) return;
      final next = reminder.nextAfter(tz.TZDateTime.now(tz.local));
      await _plugin.zonedSchedule(
        id: _id,
        title: t.notifTitle,
        body: t.notifBody,
        scheduledDate: tz.TZDateTime.from(next, tz.local),
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfMonthAndTime,
      );
    } catch (e) {
      _scheduled = null;
      debugPrint('Không hẹn được thông báo: $e');
    }
  }

  /// Múi giờ của máy. Gói timezone không tự đọc được tên múi giờ, nên chọn
  /// Việt Nam nếu máy đang +7, nếu không thì một múi giờ cùng độ lệch.
  static tz.Location _deviceLocation() {
    final offset = DateTime.now().timeZoneOffset;
    final vn = tz.getLocation('Asia/Ho_Chi_Minh');
    if (vn.currentTimeZone.offset == offset) return vn;
    for (final loc in tz.timeZoneDatabase.locations.values) {
      if (loc.currentTimeZone.offset == offset) return loc;
    }
    return tz.UTC;
  }

  void dispose() {
    _authSub?.cancel();
    _prefsSub?.cancel();
  }
}

final reminderService = ReminderService();
