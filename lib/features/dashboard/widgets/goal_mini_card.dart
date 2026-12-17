import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/goal.dart';
import '../../../l10n/l10n.dart';
import '../../goals/widgets/goal_progress_bar.dart';

/// Thẻ mục tiêu nhỏ trong danh sách cuộn ngang (co giãn an toàn theo cỡ chữ).
class GoalMiniCard extends StatelessWidget {
  const GoalMiniCard({super.key, required this.goal});

  final Goal goal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SizedBox(
      width: 224,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            context.push('/muc-tieu/sua', extra: goal);
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.flag_rounded, size: 18, color: colors.primary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        goal.name,
                        style: theme.textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${(goal.progress * 100).round()}%',
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    GoalProgressBar(progress: goal.progress, height: 6),
                    const SizedBox(height: 8),
                    Text(
                      t.remainingAmount(formatVnd(goal.remaining)),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.of(context).chartColor(1),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
