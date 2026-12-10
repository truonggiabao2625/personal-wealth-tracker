import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/asset.dart';
import '../models/user_preferences.dart';
import 'firestore_helpers.dart';

/// Đọc/ghi cài đặt riêng (giao diện, tỷ trọng mục tiêu, lịch nhắc) tại
/// `users/{uid}/settings/preferences`.
class PreferencesRepository {
  DocumentReference<Map<String, dynamic>> get _doc =>
      currentUserDoc().collection('settings').doc('preferences');

  /// Cài đặt hiện tại, tự cập nhật khi có thay đổi.
  Stream<UserPreferences> watch() {
    return _doc.snapshots().map((snap) => UserPreferences.fromMap(snap.data()));
  }

  Future<void> setTheme(ThemePreference theme) =>
      runWrite(() => _doc.set({'theme': theme.name}, SetOptions(merge: true)));

  Future<void> setLanguage(AppLanguage language) => runWrite(
    () => _doc.set({'language': language.name}, SetOptions(merge: true)),
  );

  /// Lưu tỷ trọng mục tiêu; loại nào 0% thì bỏ đi. Rỗng là xóa mục tiêu.
  Future<void> setTargetAllocation(Map<AssetType, int> targets) => runWrite(
    () => _doc.set({
      'targetAllocation': {
        for (final e in targets.entries)
          if (e.value > 0) e.key.name: e.value,
      },
      // mergeFields: thay cả map cũ, không trộn với các loại đã đặt trước.
    }, SetOptions(mergeFields: ['targetAllocation'])),
  );

  /// Lưu lịch nhắc tích lũy; null là tắt nhắc.
  Future<void> setReminder(MonthlyReminder? reminder) => runWrite(
    () => _doc.set({
      'reminder': reminder?.toMap(),
    }, SetOptions(mergeFields: ['reminder'])),
  );
}

final preferencesRepository = PreferencesRepository();
