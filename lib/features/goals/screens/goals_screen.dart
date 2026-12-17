import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/asset.dart';
import '../../../data/models/goal.dart';
import '../../../data/repositories/asset_repository.dart';
import '../../../data/repositories/goal_repository.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/live_data_mixin.dart';
import '../../../shared/widgets/name_amount_row.dart';
import '../../../shared/widgets/page_list.dart';
import '../../../shared/widgets/section_header.dart';
import '../widgets/goal_progress_bar.dart';
import '../../../l10n/l10n.dart';

/// TV3: mục tiêu tích lũy và số tiền cần để dành.
/// Dữ liệu đọc từ Firestore `users/{uid}/goals`, tự cập nhật khi thay đổi.
class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> with LiveDataMixin {
  /// null nghĩa là đang tải.
  List<Goal>? _goals;

  /// Tài sản để tính tiến độ mục tiêu có liên kết. Đây là nguồn phụ: chưa
  /// có thì mục tiêu tạm hiện số đã lưu.
  List<Asset> _assets = const [];

  @override
  void listenToData() {
    listen(goalRepository.watchAll(), (data) => _goals = data);
    listen(
      assetRepository.watchAll(),
      (data) => _assets = data,
      onError: () {},
    );
  }

  void _addGoal() {
    HapticFeedback.lightImpact();
    context.push('/muc-tieu/them');
  }

  @override
  Widget build(BuildContext context) {
    final stored = _goals;
    if (loadFailed || stored == null) {
      return Scaffold(
        appBar: AppBar(title: Text(t.navGoals)),
        body: loadingOrError(),
      );
    }

    final goals = linkGoalsToAssets(stored, _assets);
    if (goals.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(t.navGoals)),
        // Cuộn được để không bị tràn khi xoay ngang.
        body: Center(
          child: SingleChildScrollView(
            child: EmptyState(
              icon: Icons.flag_outlined,
              title: t.noGoalsYet,
              message: t.noGoalsHint,
              actionLabel: t.addGoal,
              onAction: _addGoal,
            ),
          ),
        ),
      );
    }

    final active = goals.where((goal) => !goal.isDone).toList();
    final done = goals.where((goal) => goal.isDone).toList();
    return Scaffold(
      appBar: AppBar(title: Text(t.navGoals)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addGoal,
        icon: const Icon(Icons.add_rounded),
        label: Text(t.addGoal),
      ),
      body: PageList(
        onRefresh: refresh,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        children: [
          _SummaryCard(goals: goals, doneCount: done.length),
          if (active.isNotEmpty) ...[
            const SizedBox(height: 28),
            SectionHeader(title: t.inProgressCount(active.length)),
            for (final goal in active) _buildGoalCard(goal),
          ],
          if (done.isNotEmpty) ...[
            const SizedBox(height: 16),
            SectionHeader(title: t.completedCount(done.length)),
            for (final goal in done) _buildGoalCard(goal),
          ],
        ],
      ),
    );
  }

  Widget _buildGoalCard(Goal goal) {
    final linked = _assets.where((asset) => asset.id == goal.assetId);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _GoalCard(goal: goal, linkedAssetName: linked.firstOrNull?.name),
    );
  }
}

/// Tổng quan các mục tiêu: đã tích lũy / tổng cần, tiến độ chung có chuyển động.
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.goals, required this.doneCount});

  final List<Goal> goals;
  final int doneCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    var saved = 0;
    var target = 0;
    for (final g in goals) {
      // Phần dư của mục tiêu này không bù cho mục tiêu khác.
      saved += g.saved > g.target ? g.target : g.saved;
      target += g.target;
    }
    final progress = target == 0 ? 0.0 : (saved / target).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        // Thẻ phẳng, viền đen dày kiểu tối giản.
        color: colors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.primary, width: 1.5),
      ),
      child: Row(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: reduceMotion ? progress : 0, end: progress),
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 650),
            curve: Curves.easeOutCubic,
            builder: (context, animatedProgress, _) {
              return SizedBox(
                width: 78,
                height: 78,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: animatedProgress,
                      strokeWidth: 7,
                      strokeCap: StrokeCap.round,
                      backgroundColor: colors.surfaceContainerHighest,
                    ),
                    // FittedBox: chữ to thì thu nhỏ cho vừa vòng tròn.
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${(animatedProgress * 100).round()}%',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.saved,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    formatVnd(saved),
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                Text(
                  t.ofTarget(formatVnd(target)),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  t.goalsCompletedRatio(doneCount, goals.length),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Thẻ một mục tiêu: tiến độ, hạn chót, số cần để dành mỗi tháng.
class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal, this.linkedAssetName});

  final Goal goal;

  /// Tên tài sản liên kết, null nếu mục tiêu tự nhập số tiền.
  final String? linkedAssetName;

  /// Câu gợi ý: đã quá hạn, còn thiếu bao nhiêu, hay cần để dành mỗi tháng.
  String _advice() {
    final now = DateTime.now();
    final remaining = formatVnd(goal.remaining);
    if (goal.isOverdue(now)) return t.overdueHint(remaining);
    final perMonth = goal.monthlyNeeded(now);
    final months = goal.monthsLeft(now);
    if (perMonth == null || months == null) return t.missingAmount(remaining);
    return t.saveMonthlyToMeet(formatVnd(perMonth), months);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = colors.onSurfaceVariant;
    final gain = AppColors.of(context).gain;
    final deadline = goal.deadline;
    final accent = goal.isDone ? gain : colors.primary;

    return Card(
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
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      goal.isDone
                          ? Icons.emoji_events_rounded
                          : Icons.flag_rounded,
                      color: accent,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          goal.name,
                          style: theme.textTheme.titleSmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          deadline == null
                              ? t.noDeadline
                              : t.deadlineOn(formatDate(deadline)),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: muted,
                          ),
                        ),
                        if (linkedAssetName != null)
                          Row(
                            children: [
                              Icon(Icons.link_rounded, size: 14, color: muted),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  t.linkedToAsset(linkedAssetName!),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: muted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      goal.isDone
                          ? t.completed
                          : '${(goal.progress * 100).round()}%',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              GoalProgressBar(progress: goal.progress),
              const SizedBox(height: 10),
              NameAmountRow(
                name: Text(
                  '${formatVnd(goal.saved)} / ${formatVnd(goal.target)}',
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
                amount: goal.isDone
                    ? null
                    : Text(
                        t.remainingAmount(formatVnd(goal.remaining)),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: muted,
                        ),
                      ),
              ),
              if (!goal.isDone) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.lightbulb_outline_rounded,
                        size: 18,
                        color: colors.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _advice(),
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
