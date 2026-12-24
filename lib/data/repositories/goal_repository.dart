import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/goal.dart';
import 'firestore_helpers.dart';

/// Đọc/ghi mục tiêu tích lũy tại `users/{uid}/goals`.
class GoalRepository {
  CollectionReference<Map<String, dynamic>> get _goals =>
      currentUserDoc().collection('goals');

  /// Danh sách mục tiêu, tự cập nhật khi có thay đổi.
  Stream<List<Goal>> watchAll() =>
      watchList(_goals.orderBy('name'), Goal.fromMap);

  Future<bool> add(Goal goal) => runWrite(() => _goals.add(goal.toMap()));

  Future<bool> update(Goal goal) =>
      runWrite(() => _goals.doc(goal.id).set(goal.toMap()));

  Future<bool> delete(Goal goal) =>
      runWrite(() => _goals.doc(goal.id).delete());
}

final goalRepository = GoalRepository();
