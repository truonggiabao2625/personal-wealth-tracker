import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/report.dart';
import '../../../l10n/l10n.dart';
import 'report_charts.dart';

/// Biểu đồ tăng trưởng tổng tài sản theo 7/30/90 ngày.
class GrowthCard extends StatefulWidget {
  const GrowthCard({
    super.key,
    required this.history,
    required this.currentTotal,
    required this.now,
  });

  final List<NetWorthPoint> history;
  final int currentTotal;
  final DateTime now;

  @override
  State<GrowthCard> createState() => _GrowthCardState();
}

class _GrowthCardState extends State<GrowthCard> {
  int _days = 30;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final series = growthSeries(
      widget.history,
      widget.now,
      _days,
      currentTotal: widget.currentTotal,
    );

    final first = series.first.total;
    final change = widget.currentTotal - first;
    final rate = first > 0 ? change / first : null;
    final changeColor = AppColors.of(context).forAmount(change);

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<int>(
              showSelectedIcon: false,
              segments: [
                for (final days in const [7, 30, 90])
                  ButtonSegment(
                    value: days,
                    // Chữ to thì thu nhỏ cho vừa nút, không bị cắt mất.
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(t.daysN(days)),
                    ),
                  ),
              ],
              selected: {_days},
              onSelectionChanged: (value) {
                HapticFeedback.selectionClick();
                setState(() => _days = value.first);
              },
            ),
            const SizedBox(height: 16),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                formatVnd(widget.currentTotal),
                style: theme.textTheme.headlineSmall,
              ),
            ),
            if (series.length >= 2) ...[
              const SizedBox(height: 2),
              Row(
                children: [
                  Icon(trendIcon(change), size: 18, color: changeColor),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      formatProfit(change, rate) + t.inDays(series.length),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: changeColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            if (series.length < 2)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  t.growthChartEmpty,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              )
            else ...[
              GrowthLineChart(
                values: [for (final p in series) p.total],
                lineColor: colors.primary,
                endColor: colors.tertiary,
                gridColor: colors.outlineVariant,
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(
                    formatDate(series.first.date),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    t.today,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
