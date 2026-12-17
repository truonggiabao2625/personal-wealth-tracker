import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/formatters.dart';
import '../../../data/models/goal.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/divided_card.dart';
import '../../../shared/widgets/empty_state.dart';

/// Bảng kéo lên từ đáy: tối đa 3 mục tiêu cần để dành tiền.
void showRemindersSheet(BuildContext context, List<Goal> activeGoals) {
  HapticFeedback.selectionClick();
  final now = DateTime.now();
  showModalBottomSheet<void>(
    context: context,
    // Hiện trên cả thanh tab bên dưới.
    useRootNavigator: true,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      final colors = theme.colorScheme;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.savingsReminders, style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                t.remindersSubtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              if (activeGoals.isEmpty)
                // Column căn trái nên phải cho rộng hết khung thì khối
                // mới nằm giữa.
                SizedBox(
                  width: double.infinity,
                  child: EmptyState(
                    icon: Icons.notifications_none_rounded,
                    title: t.noNewReminders,
                    message: t.noActiveGoals,
                  ),
                )
              else
                DividedCard(
                  indent: 64,
                  children: [
                    for (final goal in activeGoals.take(3))
                      _ReminderTile(goal: goal, now: now),
                  ],
                ),
              const SizedBox(height: 12),
              // Rộng hết khung để cân với khối căn giữa phía trên.
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    context.go('/cai-dat');
                  },
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: Text(t.setMonthlyReminder),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({required this.goal, required this.now});

  final Goal goal;
  final DateTime now;

  String _advice() {
    final remaining = formatVnd(goal.remaining);
    if (goal.isOverdue(now)) return t.overdueShort(remaining);
    final perMonth = goal.monthlyNeeded(now);
    if (perMonth == null) return t.missingAmount(remaining);
    return t.shouldSaveMonthly(formatVnd(perMonth));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: colors.primary.withValues(alpha: 0.16),
        foregroundColor: colors.primary,
        child: const Icon(Icons.flag_rounded, size: 20),
      ),
      title: Text(goal.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(_advice(), maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Text(
        '${(goal.progress * 100).round()}%',
        style: theme.textTheme.titleSmall?.copyWith(color: colors.primary),
      ),
      onTap: () {
        Navigator.pop(context);
        context.push('/muc-tieu/sua', extra: goal);
      },
    );
  }
}
