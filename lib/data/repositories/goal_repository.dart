import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/goal.dart';
import 'firestore_helpers.dart';

/// CN19 – Đọc/ghi mục tiêu tích lũy tại `users/{uid}/goals`.
class GoalRepository {
  CollectionReference<Map<String, dynamic>> get _goals =>
      currentUserDoc().collection('goals');

  /// Danh sách mục tiêu, tự cập nhật khi có thay đổi.
  Stream<List<Goal>> watchAll() {
    return _goals.orderBy('name').snapshots().map(
          (snap) => [
            for (final doc in snap.docs) Goal.fromMap(doc.id, doc.data()),
          ],
        );
  }

  Future<void> add(Goal goal) => runWrite(() => _goals.add(goal.toMap()));

  Future<void> update(Goal goal) =>
      runWrite(() => _goals.doc(goal.id).set(goal.toMap()));

  Future<void> delete(Goal goal) =>
      runWrite(() => _goals.doc(goal.id).delete());
}

final goalRepository = GoalRepository();
