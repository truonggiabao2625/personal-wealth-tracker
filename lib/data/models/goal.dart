import 'model_utils.dart';

/// Mục tiêu tích lũy (CN19–20). Số tiền tính bằng đồng (VND).
class Goal {
  const Goal({
    required this.id,
    required this.name,
    required this.target,
    required this.saved,
    this.deadline,
  });

  final String id;
  final String name;
  final int target;
  final int saved;
  final DateTime? deadline;

  /// Đọc từ document `users/{uid}/goals/{id}`.
  factory Goal.fromMap(String id, Map<String, dynamic> map) {
    return Goal(
      id: id,
      name: readString(map['name']),
      target: readInt(map['target']),
      saved: readInt(map['saved']),
      deadline: readOptionalDate(map['deadline']),
    );
  }

  /// Dữ liệu ghi lên Firestore (không gồm [id]).
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'target': target,
      'saved': saved,
      'deadline': deadline,
    };
  }

  /// Tỉ lệ hoàn thành từ 0 đến 1.
  double get progress {
    if (target <= 0) return 0;
    return (saved / target).clamp(0, 1).toDouble();
  }

  /// Số tiền còn thiếu (không âm).
  int get remaining => saved >= target ? 0 : target - saved;

  bool get isDone => remaining == 0;

  /// Số tháng còn lại tính từ [now] tới hạn chót, làm tròn lên, ít nhất 1.
  /// Trả null nếu không đặt hạn chót.
  int? monthsLeft(DateTime now) {
    final end = deadline;
    if (end == null) return null;
    var months = (end.year - now.year) * 12 + (end.month - now.month);
    if (end.day > now.day) months += 1;
    return months < 1 ? 1 : months;
  }

  /// CN20 – Số tiền cần để dành mỗi tháng để kịp hạn chót.
  /// Trả null nếu không có hạn chót; trả 0 nếu đã đủ.
  int? monthlyNeeded(DateTime now) {
    final months = monthsLeft(now);
    if (months == null) return null;
    return (remaining / months).ceil();
  }
}
