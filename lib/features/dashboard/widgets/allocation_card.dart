import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/formatters.dart';
import '../../../data/models/asset.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../assets/widgets/asset_type_style.dart';

/// Phân bổ tài sản theo loại: biểu đồ vòng và chú thích. Bấm một loại để
/// làm nổi loại đó, bấm lại để bỏ chọn.
class AllocationCard extends StatefulWidget {
  const AllocationCard({super.key, required this.assets});

  final List<Asset> assets;

  @override
  State<AllocationCard> createState() => _AllocationCardState();
}

class _AllocationCardState extends State<AllocationCard> {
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
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Màn hình rộng thì đặt biểu đồ và chú thích cạnh nhau.
            if (constraints.maxWidth >= 500) {
              return Row(
                children: [
                  chart,
                  const SizedBox(width: 20),
                  Expanded(child: legend),
                ],
              );
            }
            return Column(
              children: [chart, const SizedBox(height: 16), legend],
            );
          },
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

    // Chữ ở giữa vòng tròn.
    final String label;
    final String percent;
    if (selected == null) {
      label = t.groupCount(parts.length);
      percent = '100%';
    } else {
      label = selected.label;
      percent = _percentOf(parts.firstWhere((p) => p.key == selected).value);
    }

    return GestureDetector(
      onTap: selected == null ? null : () => _select(null),
      child: SizedBox(
        width: 164,
        height: 164,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: const Size(164, 164),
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
            Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      percent,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: selected?.color(context) ?? colors.onSurface,
                      ),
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
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                type.label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: isSelected ? FontWeight.w700 : null,
                ),
              ),
            ),
            Text(
              formatVnd(part.value),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(
              width: 48,
              child: Text(
                _percentOf(part.value),
                textAlign: TextAlign.right,
                style: theme.textTheme.titleSmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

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
    const strokeWidth = 18.0;
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    if (total <= 0) {
      final paint = Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth;
      canvas.drawCircle(center, radius, paint);
      return;
    }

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
        ..strokeWidth = segment.selected ? strokeWidth : strokeWidth - 3
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(rect, startAngle + gap / 2, drawSweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter oldDelegate) =>
      oldDelegate.segments != segments || oldDelegate.trackColor != trackColor;
}
