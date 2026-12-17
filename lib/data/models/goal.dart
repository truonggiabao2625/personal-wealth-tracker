import 'asset.dart';
import 'model_utils.dart';

/// Mục tiêu tích lũy. Số tiền tính bằng đồng (VND).
class Goal {
  const Goal({
    required this.id,
    required this.name,
    required this.target,
    required this.saved,
    this.deadline,
    this.assetId,
  });

  final String id;
  final String name;
  final int target;
  final int saved;
  final DateTime? deadline;

  /// Tài sản liên kết: nếu có, số đã tích lũy lấy theo giá trị tài sản này
  /// (xem [linkGoalsToAssets]). null là tự nhập tay.
  final String? assetId;

  /// Đọc từ document `users/{uid}/goals/{id}`.
  factory Goal.fromMap(String id, Map<String, dynamic> map) {
    return Goal(
      id: id,
      name: readString(map['name']),
      target: readInt(map['target']),
      saved: readInt(map['saved']),
      deadline: readOptionalDate(map['deadline']),
      assetId: _readAssetId(map['assetId']),
    );
  }

  /// Dữ liệu ghi lên Firestore (không gồm [id]).
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'target': target,
      'saved': saved,
      'deadline': deadline,
      'assetId': assetId,
    };
  }

  Goal copyWith({int? saved}) {
    return Goal(
      id: id,
      name: name,
      target: target,
      saved: saved ?? this.saved,
      deadline: deadline,
      assetId: assetId,
    );
  }

  /// Tỉ lệ hoàn thành từ 0 đến 1.
  double get progress {
    if (target <= 0) return 0;
    return (saved / target).clamp(0, 1).toDouble();
  }

  /// Số tiền còn thiếu (không âm).
  int get remaining => saved >= target ? 0 : target - saved;

  bool get isDone => remaining == 0;

  /// Đã qua ngày hạn chót mà chưa đủ tiền. Hạn là hôm nay thì chưa quá hạn.
  bool isOverdue(DateTime now) {
    final end = deadline;
    if (end == null || isDone) return false;
    return DateTime(end.year, end.month, end.day)
        .isBefore(DateTime(now.year, now.month, now.day));
  }

  /// Số tháng còn lại tính từ [now] tới hạn chót, làm tròn lên, ít nhất 1.
  /// Trả null nếu không đặt hạn chót.
  int? monthsLeft(DateTime now) {
    final end = deadline;
    if (end == null) return null;
    var months = (end.year - now.year) * 12 + (end.month - now.month);
    if (end.day > now.day) months += 1;
    return months < 1 ? 1 : months;
  }

  /// Số tiền cần để dành mỗi tháng để kịp hạn chót.
  /// Trả null nếu không có hạn chót; trả 0 nếu đã đủ.
  int? monthlyNeeded(DateTime now) {
    final months = monthsLeft(now);
    if (months == null) return null;
    return (remaining / months).ceil();
  }
}

/// Số đã tích lũy lấy theo giá trị tài sản liên kết (âm thì coi là 0).
int savedFromAsset(Asset asset) => asset.value < 0 ? 0 : asset.value;

/// Liên kết cần lưu cho mục tiêu: bỏ [assetId] nếu tài sản đó không còn.
/// [assets] là null khi chưa tải được danh sách: giữ nguyên liên kết cũ,
/// vì chưa biết tài sản còn hay không.
String? goalLinkToSave(String? assetId, List<Asset>? assets) {
  if (assets == null || assets.any((a) => a.id == assetId)) return assetId;
  return null;
}

String? _readAssetId(Object? value) =>
    value is String && value.isNotEmpty ? value : null;

/// Thay số đã tích lũy của các mục tiêu có liên kết tài sản bằng giá trị
/// hiện tại của tài sản đó (âm thì coi là 0). Tài sản đã bị xóa thì giữ
/// nguyên số đã lưu.
List<Goal> linkGoalsToAssets(List<Goal> goals, List<Asset> assets) {
  final values = {for (final a in assets) a.id: savedFromAsset(a)};
  return [
    for (final goal in goals)
      if (values[goal.assetId] case final value?)
        goal.copyWith(saved: value)
      else
        goal,
  ];
}
