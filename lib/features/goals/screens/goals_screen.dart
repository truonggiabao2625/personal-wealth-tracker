import 'dart:async';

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
import '../../../shared/widgets/responsive_center.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/stream_view.dart';
import '../widgets/goal_progress_bar.dart';

/// TV3: mục tiêu tích lũy và số tiền cần để dành.
/// Dữ liệu đọc từ Firestore `users/{uid}/goals`, tự cập nhật khi thay đổi.
class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  final Stream<List<Goal>> _goalsStream = goalRepository.watchAll();

  /// Tài sản để tính tiến độ mục tiêu có liên kết; chưa tải xong thì
  /// mục tiêu tạm hiện số đã lưu.
  List<Asset> _assets = const [];
  late final StreamSubscription<List<Asset>> _assetsSub;

  @override
  void initState() {
    super.initState();
    _assetsSub = assetRepository.watchAll().listen(
          (v) => setState(() => _assets = v),
          onError: (_) {},
        );
  }

  @override
  void dispose() {
    _assetsSub.cancel();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    HapticFeedback.lightImpact();
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return StreamView<List<Goal>>(
      stream: _goalsStream,
      title: 'Mục tiêu',
      builder: _buildLoaded,
    );
  }

  Widget _buildLoaded(BuildContext context, List<Goal> stored) {
    final goals = linkGoalsToAssets(stored, _assets);
    final assetNames = {for (final a in _assets) a.id: a.name};
    final active = goals.where((g) => !g.isDone).toList();
    final done = goals.where((g) => g.isDone).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Mục tiêu')),
      // Chưa có mục tiêu thì nút ở giữa màn hình đã đủ, không lặp lại.
      floatingActionButton: goals.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () {
                HapticFeedback.lightImpact();
                context.push('/muc-tieu/them');
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('Thêm mục tiêu'),
            ),
      body: goals.isEmpty
          ? Center(
              child: EmptyState(
                icon: Icons.flag_outlined,
                title: 'Chưa có mục tiêu nào',
                message: 'Đặt mục tiêu để biết mỗi tháng cần để dành bao nhiêu.',
                actionLabel: 'Thêm mục tiêu',
                onAction: () => context.push('/muc-tieu/them'),
              ),
            )
          : RefreshIndicator(
              onRefresh: _onRefresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                children: [
                  ResponsiveCenter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SummaryCard(
                          goals: goals,
                          doneCount: done.length,
                        ),
                        if (active.isNotEmpty) ...[
                          const SizedBox(height: 28),
                          SectionHeader(
                            title: 'Đang thực hiện (${active.length})',
                          ),
                          for (final goal in active)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _GoalCard(
                                goal: goal,
                                linkedAssetName: assetNames[goal.assetId],
                              ),
                            ),
                        ],
                        if (done.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          SectionHeader(
                            title: 'Đã hoàn thành (${done.length})',
                          ),
                          for (final goal in done)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _GoalCard(
                                goal: goal,
                                linkedAssetName: assetNames[goal.assetId],
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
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
            duration:
                reduceMotion ? Duration.zero : const Duration(milliseconds: 650),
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
                    Center(
                      child: Text(
                        '${(animatedProgress * 100).round()}%',
                        style: theme.textTheme.titleMedium,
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
                  'Đã tích lũy',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(formatVnd(saved),
                      style: theme.textTheme.titleLarge),
                ),
                Text(
                  'trên ${formatVnd(target)}',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 6),
                Text(
                  '$doneCount/${goals.length} mục tiêu hoàn thành',
                  style: theme.textTheme.labelMedium
                      ?.copyWith(color: colors.primary),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = colors.onSurfaceVariant;
    final gain = AppColors.of(context).gain;
    final now = DateTime.now();
    final perMonth = goal.monthlyNeeded(now);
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
                              ? 'Không đặt hạn'
                              : 'Hạn chót ${formatDate(deadline)}',
                          style:
                              theme.textTheme.bodySmall?.copyWith(color: muted),
                        ),
                        if (linkedAssetName != null)
                          Row(
                            children: [
                              Icon(Icons.link_rounded, size: 14, color: muted),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  'Theo tài sản $linkedAssetName',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall
                                      ?.copyWith(color: muted),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      goal.isDone
                          ? 'Hoàn thành'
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
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${formatVnd(goal.saved)} / ${formatVnd(goal.target)}',
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                  ),
                  if (!goal.isDone)
                    Text(
                      'Còn ${formatVnd(goal.remaining)}',
                      style: theme.textTheme.labelSmall?.copyWith(color: muted),
                    ),
                ],
              ),
              if (!goal.isDone) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.lightbulb_outline_rounded,
                          size: 18, color: colors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          goal.isOverdue(now)
                              ? 'Đã quá hạn, còn thiếu '
                                  '${formatVnd(goal.remaining)}. '
                                  'Hãy dời hạn chót cho phù hợp.'
                              : perMonth == null
                              ? 'Còn thiếu ${formatVnd(goal.remaining)}'
                              : 'Cần để dành ${formatVnd(perMonth)}/tháng '
                                  'trong ${goal.monthsLeft(now)} tháng để kịp hạn',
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
