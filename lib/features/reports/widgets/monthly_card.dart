import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/report.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/divided_card.dart';
import 'report_charts.dart';

/// Thống kê tiền vào, tiền ra, chênh lệch giá 6 tháng gần nhất.
/// Chỉ liệt kê tháng có giao dịch; chưa nạp/rút lần nào thì ẩn biểu đồ.
class MonthlyCard extends StatelessWidget {
  const MonthlyCard({super.key, required this.summaries});

  final List<MonthSummary> summaries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final appColors = AppColors.of(context);
    final hasCashFlow = summaries.any((s) => s.inflow > 0 || s.outflow > 0);
    // Tháng mới nhất lên đầu.
    final activeMonths = summaries.reversed.where((s) => s.hasActivity);

    Widget legend(Color color, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, color: color),
        const SizedBox(width: 6),
        Text(label, style: theme.textTheme.labelMedium),
      ],
    );

    return DividedCard(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: hasCashFlow
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 16,
                      children: [
                        legend(appColors.gain, t.moneyIn),
                        legend(appColors.loss, t.moneyOut),
                      ],
                    ),
                    const SizedBox(height: 12),
                    MonthlyBarChart(
                      bars: [
                        for (final s in summaries)
                          MonthBar(
                            label: t.monthShort('${s.month.month}'),
                            inflow: s.inflow,
                            outflow: s.outflow,
                          ),
                      ],
                      inColor: appColors.gain,
                      outColor: appColors.loss,
                      gridColor: colors.outlineVariant,
                      labelStyle: theme.textTheme.labelSmall!.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                )
              : Text(
                  t.monthlyChartEmpty,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
        ),
        for (final s in activeMonths)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        t.monthYear(s.month.month, s.month.year),
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    Text(
                      formatSignedVnd(s.totalChange),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: appColors.forAmount(s.totalChange),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                _MonthRow(label: t.moneyIn, value: formatVnd(s.inflow)),
                _MonthRow(label: t.moneyOut, value: formatVnd(s.outflow)),
                _MonthRow(
                  label: t.priceChange,
                  value: formatSignedVnd(s.priceChange),
                ),
              ],
            ),
          ),
        if (activeMonths.isNotEmpty && activeMonths.length < summaries.length)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Text(
              t.otherMonthsEmpty,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

class _MonthRow extends StatelessWidget {
  const _MonthRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(value, style: style),
      ],
    );
  }
}
