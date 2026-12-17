import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/divided_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/live_data_mixin.dart';
import '../../../shared/widgets/page_list.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/skeleton.dart';
import '../../transactions/widgets/transaction_tile.dart';
import '../widgets/allocation_card.dart';
import '../widgets/drift_warning.dart';
import '../widgets/goal_mini_card.dart';
import '../widgets/greeting.dart';
import '../widgets/net_worth_card.dart';
import '../widgets/quick_actions_row.dart';
import '../widgets/reminders_sheet.dart';

/// TV3: Tổng quan. Tổng tài sản, phân bổ theo loại, mục tiêu đang chạy và
/// giao dịch gần đây. Mỗi phần là một widget riêng trong `widgets/`.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with LiveDataMixin {
  // Ba nguồn dữ liệu chính; null nghĩa là đang tải.
  List<Asset>? _assets;
  List<AssetTransaction>? _transactions;
  List<Goal>? _goals;

  // Hai nguồn phụ: chưa có thì chỉ thiếu cảnh báo lệch tỷ trọng và biểu đồ
  // nhỏ, không chặn cả màn hình.
  UserPreferences _preferences = const UserPreferences();
  List<NetWorthPoint> _history = const [];

  @override
  void listenToData() {
    listen(assetRepository.watchAll(), (data) => _assets = data);
    listen(transactionRepository.watchAll(), (data) => _transactions = data);
    listen(goalRepository.watchAll(), (data) => _goals = data);
    listen(
      preferencesRepository.watch(),
      (data) => _preferences = data,
      onError: () {},
    );
    listen(
      netWorthRepository.watchHistory(),
      (data) => _history = data,
      onError: () {},
    );
  }

  @override
  Widget build(BuildContext context) {
    final assets = _assets;
    final transactions = _transactions;
    final allGoals = _goals;
    if (loadFailed ||
        assets == null ||
        transactions == null ||
        allGoals == null) {
      return Scaffold(
        body: SafeArea(
          child: loadingOrError(const SkeletonList(hero: true, rows: 4)),
        ),
      );
    }

    final now = DateTime.now();
    final total = totalValue(assets);
    final goals = linkGoalsToAssets(
      allGoals,
      assets,
    ).where((goal) => !goal.isDone).toList();
    final last30Days = growthSeries(_history, now, 30, currentTotal: total);
    final drifts = allocationDrift(assets, _preferences.targetAllocation);

    return Scaffold(
      body: SafeArea(
        child: PageList(
          onRefresh: refresh,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            Greeting(
              hasNotifications: goals.isNotEmpty,
              onOpenNotifications: () => showRemindersSheet(context, goals),
            ),
            const SizedBox(height: 18),
            NetWorthCard(
              total: total,
              trend: [for (final point in last30Days) point.total],
              monthFlow: netFlowInMonth(transactions, now),
              assetCount: assets.length,
            ),
            const SizedBox(height: 14),
            const QuickActionsRow(),
            const SizedBox(height: 28),
            SectionHeader(title: t.allocation),
            DriftWarning(offCount: drifts.where((d) => d.isOff()).length),
            AllocationCard(assets: assets),
            const SizedBox(height: 28),
            SectionHeader(
              title: t.goalsInProgress,
              actionLabel: t.viewAll,
              onAction: () => context.go('/muc-tieu'),
            ),
            _buildGoals(goals),
            const SizedBox(height: 28),
            SectionHeader(
              title: t.recentTransactions,
              actionLabel: t.viewAll,
              onAction: () => context.push('/tong-quan/giao-dich'),
            ),
            _buildRecentTransactions(transactions),
          ],
        ),
      ),
    );
  }

  /// Các mục tiêu chưa xong, xếp ngang và cuộn được.
  Widget _buildGoals(List<Goal> goals) {
    if (goals.isEmpty) {
      return Card(
        child: EmptyState(
          icon: Icons.flag_outlined,
          title: t.noRunningGoals,
          message: t.noRunningGoalsHint,
          actionLabel: t.addGoal,
          onAction: () => context.push('/muc-tieu/them'),
        ),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      // IntrinsicHeight để các thẻ cao bằng nhau.
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [for (final goal in goals) GoalMiniCard(goal: goal)],
        ),
      ),
    );
  }

  /// 4 giao dịch mới nhất (repository đã xếp mới nhất lên đầu).
  Widget _buildRecentTransactions(List<AssetTransaction> transactions) {
    if (transactions.isEmpty) {
      return Card(
        child: EmptyState(
          icon: Icons.receipt_long_outlined,
          title: t.noTransactionsYet,
          message: t.firstTxHint,
          actionLabel: t.addTransaction,
          onAction: () => context.push('/tong-quan/giao-dich/them'),
        ),
      );
    }
    return DividedCard(
      indent: 72,
      children: [
        for (final item in transactions.take(4)) TransactionTile(item: item),
      ],
    );
  }
}
