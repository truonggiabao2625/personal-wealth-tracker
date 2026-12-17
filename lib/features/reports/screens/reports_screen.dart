import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../data/models/asset.dart';
import '../../../data/models/asset_transaction.dart';
import '../../../data/models/report.dart';
import '../../../data/models/user_preferences.dart';
import '../../../data/repositories/asset_repository.dart';
import '../../../data/repositories/net_worth_repository.dart';
import '../../../data/repositories/preferences_repository.dart';
import '../../../data/repositories/transaction_repository.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/live_data_mixin.dart';
import '../../../shared/widgets/page_list.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/skeleton.dart';
import '../widgets/allocation_target_card.dart';
import '../widgets/growth_card.dart';
import '../widgets/monthly_card.dart';
import '../widgets/profit_card.dart';

/// Màn báo cáo: tăng trưởng tài sản, lãi/lỗ từng tài sản, thống kê theo
/// tháng, tỷ trọng mục tiêu; lối vào máy tính lãi kép.
/// Phép tính nằm ở `data/models/report.dart`, mỗi thẻ nằm ở `widgets/`.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> with LiveDataMixin {
  // null nghĩa là đang tải.
  List<Asset>? _assets;
  List<AssetTransaction>? _transactions;
  List<NetWorthPoint>? _history;
  UserPreferences? _preferences;

  @override
  void listenToData() {
    listen(assetRepository.watchAll(), (data) => _assets = data);
    listen(transactionRepository.watchAll(), (data) => _transactions = data);
    listen(netWorthRepository.watchHistory(), (data) => _history = data);
    listen(preferencesRepository.watch(), (data) => _preferences = data);
  }

  /// Mở màn khác, kèm dữ liệu [extra] nếu màn đó cần.
  void _open(String path, {Object? extra}) {
    HapticFeedback.selectionClick();
    context.push(path, extra: extra);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t.reports)),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    final assets = _assets;
    final transactions = _transactions;
    final history = _history;
    final targets = _preferences?.targetAllocation;
    if (loadFailed ||
        assets == null ||
        transactions == null ||
        history == null ||
        targets == null) {
      return loadingOrError(const SkeletonList(hero: true, rows: 3));
    }

    final now = DateTime.now();
    final total = totalValue(assets);
    void editTargets() => _open('/tong-quan/bao-cao/ty-trong', extra: targets);

    return PageList(
      children: [
        SectionHeader(title: t.netWorthGrowth),
        GrowthCard(history: history, currentTotal: total, now: now),
        const SizedBox(height: 28),
        SectionHeader(title: t.profitByAsset),
        ProfitCard(items: profitByAsset(assets, transactions)),
        const SizedBox(height: 28),
        SectionHeader(
          title: t.targetAllocation,
          actionLabel: targets.isEmpty ? null : t.edit,
          onAction: editTargets,
        ),
        AllocationTargetCard(
          drifts: allocationDrift(assets, targets),
          hasTargets: targets.isNotEmpty,
          onEdit: editTargets,
        ),
        const SizedBox(height: 28),
        SectionHeader(title: t.tools),
        _ToolCard(
          icon: Icons.calculate_outlined,
          title: t.compoundCalculator,
          subtitle: t.compoundTeaser,
          onTap: () => _open('/tong-quan/bao-cao/lai-kep', extra: total),
        ),
        const SizedBox(height: 8),
        _ToolCard(
          icon: Icons.currency_exchange_rounded,
          title: t.goldAndRates,
          subtitle: t.marketTeaser,
          onTap: () => _open('/thi-truong'),
        ),
        const SizedBox(height: 28),
        SectionHeader(title: t.monthlyStats),
        MonthlyCard(summaries: monthlySummaries(transactions, now)),
      ],
    );
  }
}

/// Thẻ dẫn tới một công cụ (máy tính lãi kép, giá vàng).
class _ToolCard extends StatelessWidget {
  const _ToolCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}
