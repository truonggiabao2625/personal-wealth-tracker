import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/asset.dart';
import '../../../data/models/asset_transaction.dart';
import '../../../data/models/goal.dart';
import '../../../data/models/report.dart';
import '../../../data/models/user_preferences.dart';
import '../../../data/repositories/asset_repository.dart';
import '../../../data/repositories/goal_repository.dart';
import '../../../data/repositories/net_worth_repository.dart';
import '../../../data/repositories/preferences_repository.dart';
import '../../../data/repositories/transaction_repository.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/responsive_center.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/stream_view.dart';
import '../../../shared/widgets/skeleton.dart';
import '../../assets/widgets/asset_type_style.dart';
import '../../auth/data/auth_repository.dart';
import '../../goals/widgets/goal_progress_bar.dart';
import '../../transactions/widgets/transaction_tile.dart';
import '../../../l10n/l10n.dart';

/// TV3: dashboard tài sản ròng, biểu đồ, báo cáo.
/// Dữ liệu lấy từ Firestore: tài sản, giao dịch và mục tiêu của người dùng.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // Ba nguồn dữ liệu; null nghĩa là đang tải.
  List<Asset>? _assets;
  List<AssetTransaction>? _transactions;
  List<Goal>? _goals;

  /// Chỉ dùng để cảnh báo lệch tỷ trọng; chưa tải được thì bỏ qua.
  UserPreferences _preferences = const UserPreferences();

  /// Lịch sử tổng tài sản cho biểu đồ nhỏ; chưa tải được thì không vẽ.
  List<NetWorthPoint> _history = const [];
  bool _hasError = false;
  final _subscriptions = <StreamSubscription<Object?>>[];

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  void _retry() {
    setState(() => _hasError = false);
    _subscribe();
  }

  void _subscribe() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
    void onError(Object _) {
      if (mounted) setState(() => _hasError = true);
    }

    _subscriptions.addAll([
      assetRepository.watchAll().listen(
            (v) => setState(() => _assets = v),
            onError: onError,
          ),
      transactionRepository.watchAll().listen(
            (v) => setState(() => _transactions = v),
            onError: onError,
          ),
      goalRepository.watchAll().listen(
            (v) => setState(() => _goals = v),
            onError: onError,
          ),
      preferencesRepository.watch().listen(
            (v) => setState(() => _preferences = v),
            onError: (_) {},
          ),
      netWorthRepository.watchHistory().listen(
            (v) => setState(() => _history = v),
            onError: (_) {},
          ),
    ]);
  }

  @override
  void dispose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    super.dispose();
  }

  Future<void> _onRefresh() async {
    HapticFeedback.lightImpact();
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (mounted) setState(() {});
  }

  void _showNotificationsSheet(BuildContext context, List<Goal> activeGoals) {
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
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: colors.onSurfaceVariant),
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
                  Card(
                    child: Column(
                      children: [
                        for (var i = 0; i < activeGoals.length && i < 3; i++) ...[
                          if (i > 0) const Divider(indent: 64),
                          _ReminderTile(goal: activeGoals[i], now: now),
                        ],
                      ],
                    ),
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

  @override
  Widget build(BuildContext context) {
    if (_hasError) return Scaffold(body: LoadErrorView(onRetry: _retry));
    final assets = _assets;
    final transactions = _transactions;
    final allGoals = _goals;
    if (assets == null || transactions == null || allGoals == null) {
      return const Scaffold(
        body: SafeArea(child: SkeletonList(hero: true, rows: 4)),
      );
    }
    final goals = linkGoalsToAssets(allGoals, assets)
        .where((g) => !g.isDone)
        .toList();
    // Repository đã sắp xếp mới nhất lên đầu.
    final recent = transactions;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _onRefresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              ResponsiveCenter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Greeting(
                      hasNotifications: goals.isNotEmpty,
                      onOpenNotifications: () =>
                          _showNotificationsSheet(context, goals),
                    ),
                    const SizedBox(height: 18),
                    _NetWorthCard(
                      total: totalValue(assets),
                      trend: [
                        for (final p in growthSeries(
                          _history,
                          DateTime.now(),
                          30,
                          currentTotal: totalValue(assets),
                        ))
                          p.total,
                      ],
                      monthFlow: netFlowInMonth(transactions, DateTime.now()),
                      assetCount: assets.length,
                    ),
                    const SizedBox(height: 14),
                    const _QuickActionsRow(),
                    const SizedBox(height: 28),
                    SectionHeader(title: t.allocation),
                    _DriftWarning(
                      offCount: allocationDrift(
                        assets,
                        _preferences.targetAllocation,
                      ).where((d) => d.isOff()).length,
                    ),
                    _AllocationCard(assets: assets),
                    const SizedBox(height: 28),
                    SectionHeader(
                      title: t.goalsInProgress,
                      actionLabel: t.viewAll,
                      onAction: () => context.go('/muc-tieu'),
                    ),
                    if (goals.isEmpty)
                      Card(
                        child: EmptyState(
                          icon: Icons.flag_outlined,
                          title: t.noRunningGoals,
                          message: t.noRunningGoalsHint,
                          actionLabel: t.addGoal,
                          onAction: () => context.push('/muc-tieu/them'),
                        ),
                      )
                    else
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < goals.length; i++) ...[
                                if (i > 0) const SizedBox(width: 12),
                                _GoalMiniCard(goal: goals[i]),
                              ],
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 28),
                    SectionHeader(
                      title: t.recentTransactions,
                      actionLabel: t.viewAll,
                      onAction: () => context.push('/tong-quan/giao-dich'),
                    ),
                    if (recent.isEmpty)
                      Card(
                        child: EmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: t.noTransactionsYet,
                          message: t.firstTxHint,
                          actionLabel: t.addTransaction,
                          onAction: () =>
                              context.push('/tong-quan/giao-dich/them'),
                        ),
                      )
                    else
                      Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            for (var i = 0;
                                i < recent.length && i < 4;
                                i++) ...[
                              if (i > 0) const Divider(indent: 72),
                              TransactionTile(item: recent[i]),
                            ],
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({required this.goal, required this.now});

  final Goal goal;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final perMonth = goal.monthlyNeeded(now);

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: colors.primary.withValues(alpha: 0.16),
        foregroundColor: colors.primary,
        child: const Icon(Icons.flag_rounded, size: 20),
      ),
      title: Text(goal.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        goal.isOverdue(now)
            ? t.overdueShort(formatVnd(goal.remaining))
            : perMonth == null
            ? t.missingAmount(formatVnd(goal.remaining))
            : t.shouldSaveMonthly(formatVnd(perMonth)),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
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

/// Lời chào theo khung giờ kèm tên người đăng nhập.
class _Greeting extends StatelessWidget {
  const _Greeting({
    required this.hasNotifications,
    required this.onOpenNotifications,
  });

  final bool hasNotifications;
  final VoidCallback onOpenNotifications;

  String _greetingText(int hour) {
    if (hour < 12) return t.goodMorning;
    if (hour < 18) return t.goodAfternoon;
    return t.goodEvening;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greetingText(DateTime.now().hour),
                style: theme.textTheme.bodyLarge
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              // Nghe userChanges để tên đổi ở Cài đặt hiện ngay ở đây.
              StreamBuilder(
                stream: authRepository.userChanges(),
                initialData: authRepository.currentUser,
                builder: (context, snapshot) {
                  final name = snapshot.data?.displayName?.trim() ?? '';
                  return Text(
                    name.isNotEmpty ? name : t.there,
                    style: theme.textTheme.headlineSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  );
                },
              ),
            ],
          ),
        ),
        Badge(
          isLabelVisible: hasNotifications,
          smallSize: 8,
          backgroundColor: theme.colorScheme.primary,
          child: IconButton.filledTonal(
            tooltip: t.remindersTooltip,
            onPressed: onOpenNotifications,
            icon: const Icon(Icons.notifications_none_rounded),
          ),
        ),
      ],
    );
  }
}

/// Thẻ tổng tài sản: khối đen, có nút ẩn/hiện số tiền mượt mà.
class _NetWorthCard extends StatefulWidget {
  const _NetWorthCard({
    required this.total,
    required this.trend,
    required this.monthFlow,
    required this.assetCount,
  });

  final int total;

  /// Tổng tài sản mỗi ngày trong 30 ngày qua, cũ nhất trước.
  final List<int> trend;
  final int monthFlow;
  final int assetCount;

  @override
  State<_NetWorthCard> createState() => _NetWorthCardState();
}

class _NetWorthCardState extends State<_NetWorthCard> {
  bool _hidden = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final onCard = colors.onPrimary;
    final flow = widget.monthFlow;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final amountStyle = theme.textTheme.headlineLarge
        ?.copyWith(color: onCard, fontWeight: FontWeight.w800);
    final flowText = t.flowThisMonth(
      '${flow >= 0 ? '+' : '−'}${formatVnd(flow.abs())}',
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 12, 20),
      decoration: BoxDecoration(
        // Khối đen phẳng, bóng cam đổ cứng.
        color: colors.primary,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(color: colors.tertiary, offset: const Offset(6, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                t.netWorth,
                style: theme.textTheme.titleSmall?.copyWith(color: onCard),
              ),
              const Spacer(),
              IconButton(
                tooltip: _hidden ? t.showAmounts : t.hideAmounts,
                color: onCard,
                onPressed: () {
                  HapticFeedback.lightImpact();
                  setState(() => _hidden = !_hidden);
                },
                icon: Icon(
                  _hidden
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
            ],
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Align(
              key: ValueKey(_hidden),
              alignment: Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: _hidden
                    ? Text('••••••••• ₫', style: amountStyle)
                    : TweenAnimationBuilder<double>(
                        // Lần đầu đếm từ 0 lên; khi số đổi thì chạy từ số cũ
                        // sang số mới.
                        tween: Tween(end: widget.total.toDouble()),
                        duration: reduceMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 900),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) => Text(
                          formatVnd(value.round()),
                          semanticsLabel: formatVnd(widget.total),
                          style: amountStyle,
                        ),
                      ),
              ),
            ),
          ),
          if (!_hidden && widget.trend.length >= 2) ...[
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _Sparkline(
                values: widget.trend,
                color: colors.tertiary,
                reduceMotion: reduceMotion,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Pill(
                icon: flow >= 0
                    ? Icons.trending_up_rounded
                    : Icons.trending_down_rounded,
                text: _hidden ? t.flowThisMonth('•••') : flowText,
              ),
              _Pill(
                icon: Icons.account_balance_wallet_outlined,
                text: t.assetCount(widget.assetCount),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Hàng nút thao tác nhanh ngay trong tầm ngón tay cái.
class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickActionButton(
            icon: Icons.swap_vert_rounded,
            label: t.quickTransaction,
            onTap: () => context.push('/tong-quan/giao-dich/them'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickActionButton(
            icon: Icons.add_card_rounded,
            label: t.navAssets,
            onTap: () => context.push('/tai-san/them'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickActionButton(
            icon: Icons.flag_outlined,
            label: t.navGoals,
            onTap: () => context.push('/muc-tieu/them'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickActionButton(
            icon: Icons.insights_rounded,
            label: t.reports,
            onTap: () => context.push('/tong-quan/bao-cao'),
          ),
        ),
      ],
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: colors.tertiary),
              const SizedBox(height: 6),
              // Chữ to (cài đặt cỡ chữ của điện thoại) thì thu nhỏ cho
              // vừa ô thay vì cắt mất chữ.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: theme.textTheme.labelMedium,
                  maxLines: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Nhãn nhỏ nền cam trên thẻ tổng tài sản.
/// Biểu đồ đường nhỏ, không trục, chỉ để thấy xu hướng 30 ngày.
class _Sparkline extends StatelessWidget {
  const _Sparkline({
    required this.values,
    required this.color,
    required this.reduceMotion,
  });

  final List<int> values;
  final Color color;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final change = values.last - values.first;
    return Semantics(
      label: change == 0
          ? t.trendFlat
          : change > 0
          ? t.trendUp(formatVnd(change.abs()))
          : t.trendDown(formatVnd(change.abs())),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: reduceMotion ? 1 : 0, end: 1),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, progress, _) => SizedBox(
          height: 40,
          width: double.infinity,
          child: CustomPaint(
            painter: _SparklinePainter(values, color, progress),
          ),
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter(this.values, this.color, this.progress);

  final List<int> values;
  final Color color;

  /// 0..1: phần đường đã vẽ, để đường chạy dần từ trái sang phải.
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final lo = values.reduce(math.min).toDouble();
    final hi = values.reduce(math.max).toDouble();
    final span = hi - lo;
    Offset at(int i) {
      final x = size.width * i / (values.length - 1);
      // Không đổi thì vẽ đường ngang ở giữa.
      final y = span == 0
          ? size.height / 2
          : size.height - (values[i] - lo) / span * (size.height - 4) - 2;
      return Offset(x, y);
    }

    final line = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      line.lineTo(at(i).dx, at(i).dy);
    }
    final area = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width * progress, size.height));
    canvas.drawPath(area, Paint()..color = color.withValues(alpha: 0.22));
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SparklinePainter old) =>
      old.progress != progress || old.color != color || old.values != values;
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onCard = theme.colorScheme.onPrimary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.tertiary,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: onCard),
          const SizedBox(width: 6),
          Text(
            text,
            style: theme.textTheme.labelMedium
                ?.copyWith(color: onCard, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// Phân bổ tài sản theo loại: biểu đồ vòng tương tác và chú thích.
class _AllocationCard extends StatefulWidget {
  const _AllocationCard({required this.assets});

  final List<Asset> assets;

  @override
  State<_AllocationCard> createState() => _AllocationCardState();
}

class _AllocationCardState extends State<_AllocationCard> {
  AssetType? _selectedType;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final total = totalValue(widget.assets);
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

    final selectedPart = _selectedType == null
        ? null
        : parts.where((p) => p.key == _selectedType).firstOrNull;

    final chart = GestureDetector(
      onTap: selectedPart != null
          ? () {
              HapticFeedback.selectionClick();
              setState(() => _selectedType = null);
            }
          : null,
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
                      selected: _selectedType == null || _selectedType == part.key,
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
                    selectedPart == null
                        ? t.groupCount(parts.length)
                        : selectedPart.key.label,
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
                      selectedPart == null
                          ? '100%'
                          : '${total == 0 ? 0 : (selectedPart.value * 100 / total).round()}%',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: selectedPart?.key.color(context) ??
                            colors.onSurface,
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

    final legend = Column(
      children: [
        for (final part in parts)
          InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() {
                _selectedType =
                    _selectedType == part.key ? null : part.key;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: _selectedType == part.key
                    ? part.key.color(context).withValues(alpha: 0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: part.key.color(context),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      part.key.label,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: _selectedType == part.key
                            ? FontWeight.w700
                            : null,
                      ),
                    ),
                  ),
                  Text(
                    formatVnd(part.value),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(
                    width: 48,
                    child: Text(
                      total == 0
                          ? '0%'
                          : '${(part.value * 100 / total).round()}%',
                      textAlign: TextAlign.right,
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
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
              children: [
                chart,
                const SizedBox(height: 16),
                legend,
              ],
            );
          },
        ),
      ),
    );
  }
}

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

/// Thẻ mục tiêu nhỏ trong danh sách cuộn ngang (co giãn an toàn theo cỡ chữ).
class _GoalMiniCard extends StatelessWidget {
  const _GoalMiniCard({required this.goal});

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

/// Dải cảnh báo khi danh mục lệch khỏi tỷ trọng mục tiêu; bấm để xem
/// chi tiết trong Báo cáo. Không lệch thì không hiện gì.
class _DriftWarning extends StatelessWidget {
  const _DriftWarning({required this.offCount});

  final int offCount;

  @override
  Widget build(BuildContext context) {
    if (offCount == 0) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: colors.tertiaryContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(color: colors.tertiary),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            context.push('/tong-quan/bao-cao');
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: colors.tertiary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    t.driftWarning(offCount),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onTertiaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right_rounded,
                    color: colors.onTertiaryContainer),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
