import '../models/asset.dart';
import '../models/report.dart';
import 'firestore_helpers.dart';

/// Lịch sử tài sản ròng: mỗi ngày một document
/// `users/{uid}/netWorth/{yyyy-MM-dd}` = { total, date }.
/// Ghi tự động sau mỗi lần tài sản thay đổi; TV3 dùng để vẽ biểu đồ
/// tăng trưởng.
class NetWorthRepository {
  /// Lịch sử tổng tài sản, ngày cũ nhất lên đầu, tự cập nhật khi có thay đổi.
  Stream<List<NetWorthPoint>> watchHistory() {
    return currentUserDoc()
        .collection('netWorth')
        .orderBy('date')
        .snapshots()
        .map(
          (snap) => [
            for (final doc in snap.docs) NetWorthPoint.fromMap(doc.data()),
          ],
        );
  }

  /// Cộng lại toàn bộ tài sản và ghi vào ngày hôm nay.
  Future<void> recordToday() async {
    final userDoc = currentUserDoc();
    final snap = await userDoc.collection('assets').get();
    final assets = [
      for (final doc in snap.docs) Asset.fromMap(doc.id, doc.data()),
    ];
    final now = DateTime.now();
    await runWrite(
      () => userDoc.collection('netWorth').doc(dayKey(now)).set({
        'total': totalValue(assets),
        'date': DateTime(now.year, now.month, now.day),
      }),
    );
  }
}

/// Tên document cho một ngày: 2026-12-03.
String dayKey(DateTime date) {
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '${date.year}-$m-$d';
}

final netWorthRepository = NetWorthRepository();
