import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/formatters.dart';
import '../../../data/models/asset.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/name_amount_row.dart';
import '../../assets/widgets/asset_type_style.dart';

/// Phân bổ tài sản theo loại: biểu đồ vòng bên trái, chú thích bên phải. Bấm một loại để
/// làm nổi loại đó, bấm lại để bỏ chọn.
class AllocationCard extends StatefulWidget {
  const AllocationCard({super.key, required this.assets});

  final List<Asset> assets;

  @override
  State<AllocationCard> createState() => _AllocationCardState();
}

class _AllocationCardState extends State<AllocationCard> {
  static const _chartSize = 124.0;

  /// Loại đang được chọn; null là không chọn loại nào.
  AssetType? _selected;

  void _select(AssetType? type) {
    HapticFeedback.selectionClick();
    setState(() => _selected = type);
  }

  @override
  Widget build(BuildContext context) {
    // Mỗi phần là một cặp: loại tài sản (key) và tổng giá trị (value).
    final parts = allocationByType(widget.assets);

    if (parts.isEmpty) {
      return Card(
        child: EmptyState(
          icon: Icons.pie_chart_outline_rounded,
          title: t.noAllocationData,
          message: t.noAllocationHint,
          actionLabel: t.addAsset,
          onAction: () => context.push('/tai-san/them'),
        ),
      );
    }

    // Loại đang chọn có thể vừa bị xóa hết tài sản.
    if (parts.every((part) => part.key != _selected)) _selected = null;

    final chart = _buildChart(parts);
    final legend = Column(
      children: [for (final part in parts) _buildLegendRow(part)],
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
        // Chữ to thì chú thích cần cả chiều ngang thẻ.
        child: isBigText(context)
            ? Column(children: [chart, const SizedBox(height: 12), legend])
            : Row(
                children: [
                  chart,
                  const SizedBox(width: 8),
                  Expanded(child: legend),
                ],
              ),
      ),
    );
  }

  /// Tỷ trọng của một loại so với tổng tài sản, vd. "28%".
  String _percentOf(int value) {
    final total = totalValue(widget.assets);
    return total == 0 ? '0%' : '${(value * 100 / total).round()}%';
  }

  Widget _buildChart(List<MapEntry<AssetType, int>> parts) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final selected = _selected;

    return GestureDetector(
      onTap: selected == null ? null : () => _select(null),
      child: SizedBox(
        width: _chartSize,
        height: _chartSize,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: const Size.square(_chartSize),
              painter: _DonutPainter(
                segments: [
                  for (final part in parts)
                    _DonutSegment(
                      value: part.value.toDouble(),
                      color: part.key.color(context),
                      selected: selected == null || selected == part.key,
                    ),
                ],
                trackColor: colors.surfaceContainerHighest,
              ),
            ),
            // Chữ ở giữa vòng tròn: số nhóm, hoặc tỷ trọng của loại đang chọn.
            Padding(
              padding: const EdgeInsets.all(_strokeWidth + 8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  selected == null
                      ? t.groupCount(parts.length)
                      : _percentOf(
                          parts.firstWhere((p) => p.key == selected).value,
                        ),
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendRow(MapEntry<AssetType, int> part) {
    final theme = Theme.of(context);
    final type = part.key;
    final color = type.color(context);
    final isSelected = _selected == type;

    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: () => _select(isSelected ? null : type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 5),
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          type.label,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: isSelected ? FontWeight.w700 : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _percentOf(part.value),
                        style: theme.textTheme.titleSmall,
                      ),
                    ],
                  ),
                  // Số tiền có dòng riêng nên số dài không bị ngắt đôi.
                  Text(
                    formatVnd(part.value),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Độ dày của vòng tròn.
const _strokeWidth = 16.0;

/// Một phần của vòng tròn.
class _DonutSegment {
  const _DonutSegment({
    required this.value,
    required this.color,
    required this.selected,
  });

  final double value;
  final Color color;
  final bool selected;
}

/// Vẽ biểu đồ vòng: mỗi phần là một cung tròn, góc tỉ lệ với giá trị.
class _DonutPainter extends CustomPainter {
  const _DonutPainter({required this.segments, required this.trackColor});

  final List<_DonutSegment> segments;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final total = segments.fold<double>(0, (sum, s) => sum + s.value);
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - _strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    if (total <= 0) {
      final paint = Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = _strokeWidth;
      canvas.drawCircle(center, radius, paint);
      return;
    }

    // Khe hở nhỏ giữa các phần để hai màu không dính vào nhau.
    final gap = segments.length > 1 ? 0.04 : 0.0;
    // Bắt đầu từ vị trí 12 giờ, vẽ theo chiều kim đồng hồ.
    var startAngle = -math.pi / 2;

    for (final segment in segments) {
      final sweep = (segment.value / total) * (2 * math.pi);
      final drawSweep = math.max(0.02, sweep - gap);
      final paint = Paint()
        ..color = segment.selected
            ? segment.color
            : segment.color.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = segment.selected ? _strokeWidth : _strokeWidth - 3;

      canvas.drawArc(rect, startAngle + gap / 2, drawSweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter oldDelegate) =>
      oldDelegate.segments != segments || oldDelegate.trackColor != trackColor;
}
