import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/user_preferences.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/divided_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../assets/widgets/asset_type_style.dart';

/// So tỷ trọng hiện tại với tỷ trọng mục tiêu, cảnh báo loại
/// tài sản đang lệch quá 5 điểm %.
class AllocationTargetCard extends StatelessWidget {
  const AllocationTargetCard({
    super.key,
    required this.drifts,
    required this.hasTargets,
    required this.onEdit,
  });

  final List<AllocationDrift> drifts;
  final bool hasTargets;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final appColors = AppColors.of(context);

    if (!hasTargets) {
      return Card(
        child: EmptyState(
          icon: Icons.pie_chart_outline_rounded,
          title: t.noTargetYet,
          message: t.noTargetHint,
          actionLabel: t.setTarget,
          onAction: onEdit,
        ),
      );
    }
    if (drifts.isEmpty) {
      return Card(
        child: EmptyState(
          icon: Icons.account_balance_wallet_outlined,
          title: t.noAssetsYet,
          message: t.addAssetsToCompare,
        ),
      );
    }

    final offCount = drifts.where((d) => d.isOff()).length;
    String fmt(double v) => v.toStringAsFixed(0);

    return DividedCard(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          color: offCount > 0 ? colors.tertiaryContainer : null,
          child: Row(
            children: [
              Icon(
                offCount > 0
                    ? Icons.warning_amber_rounded
                    : Icons.check_circle_outline_rounded,
                color: offCount > 0 ? colors.tertiary : appColors.gain,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  offCount > 0 ? t.driftOverFive(offCount) : t.onTarget,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: offCount > 0
                        ? colors.onTertiaryContainer
                        : colors.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
        for (final d in drifts)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(d.type.icon, size: 18, color: d.type.color(context)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        children: [
                          Text(d.type.label, style: theme.textTheme.titleSmall),
                          Text(
                            t.currentVsTarget(
                              fmt(d.currentPercent),
                              d.targetPercent,
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _DriftBar(drift: d),
                if (d.isOff()) ...[
                  const SizedBox(height: 6),
                  Text(
                    d.diff > 0
                        ? t.aboveTarget(fmt(d.diff))
                        : t.belowTarget(fmt(-d.diff)),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

/// Thanh tỷ trọng hiện tại, có vạch đánh dấu vị trí mục tiêu.
class _DriftBar extends StatelessWidget {
  const _DriftBar({required this.drift});

  final AllocationDrift drift;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final current = (drift.currentPercent / 100).clamp(0.0, 1.0);
    final target = (drift.targetPercent / 100).clamp(0.0, 1.0);
    return SizedBox(
      height: 14,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          return Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 3,
                height: 8,
                child: Container(
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                top: 3,
                height: 8,
                width: width * current,
                child: Container(
                  decoration: BoxDecoration(
                    color: drift.isOff() ? colors.tertiary : colors.primary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              // Vạch mục tiêu.
              Positioned(
                left: (width * target - 1.5).clamp(0.0, width - 3),
                top: 0,
                bottom: 0,
                width: 3,
                child: ColoredBox(color: colors.onSurface),
              ),
            ],
          );
        },
      ),
    );
  }
}
