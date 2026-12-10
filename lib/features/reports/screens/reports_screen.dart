import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/asset.dart';
import '../../../data/models/asset_transaction.dart';
import '../../../data/models/report.dart';
import '../../../data/models/user_preferences.dart';
import '../../../data/repositories/asset_repository.dart';
import '../../../data/repositories/net_worth_repository.dart';
import '../../../data/repositories/preferences_repository.dart';
import '../../../data/repositories/transaction_repository.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/responsive_center.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/stream_view.dart';
import '../../../shared/widgets/skeleton.dart';
import '../../assets/widgets/asset_type_style.dart';
import '../widgets/report_charts.dart';

/// Màn báo cáo: tăng trưởng tài sản, lãi/lỗ từng tài sản, thống kê theo
/// tháng, tỷ trọng mục tiêu; lối vào máy tính lãi kép.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  List<Asset>? _assets;
  List<AssetTransaction>? _transactions;
  List<NetWorthPoint>? _history;
  UserPreferences? _preferences;
  bool _hasError = false;
  final _subscriptions = <StreamSubscription<Object?>>[];

  @override
  void initState() {
    super.initState();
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
      netWorthRepository.watchHistory().listen(
        (v) => setState(() => _history = v),
        onError: onError,
      ),
      preferencesRepository.watch().listen(
        (v) => setState(() => _preferences = v),
        onError: onError,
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

  @override
  Widget build(BuildContext context) {
    final assets = _assets;
    final transactions = _transactions;
    final history = _history;
    final preferences = _preferences;

    Widget body;
    if (_hasError) {
      body = const LoadErrorView();
    } else if (assets == null ||
        transactions == null ||
        history == null ||
        preferences == null) {
      body = const SkeletonList(hero: true, rows: 3);
    } else {
      final now = DateTime.now();
      body = ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          ResponsiveCenter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionHeader(title: 'Tăng trưởng tài sản'),
                _GrowthCard(
                  history: history,
                  currentTotal: totalValue(assets),
                  now: now,
                ),
                const SizedBox(height: 28),
                const SectionHeader(title: 'Lãi/lỗ theo tài sản'),
                _ProfitCard(items: profitByAsset(assets, transactions)),
                const SizedBox(height: 28),
                SectionHeader(
                  title: 'Tỷ trọng mục tiêu',
                  actionLabel:
                      preferences.targetAllocation.isEmpty ? null : 'Sửa',
                  onAction: () => _editTargets(preferences),
                ),
                _AllocationTargetCard(
                  drifts: allocationDrift(
                    assets,
                    preferences.targetAllocation,
                  ),
                  hasTargets: preferences.targetAllocation.isNotEmpty,
                  onEdit: () => _editTargets(preferences),
                ),
                const SizedBox(height: 28),
                const SectionHeader(title: 'Công cụ'),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    leading: const Icon(Icons.calculate_outlined),
                    title: const Text('Máy tính lãi kép'),
                    subtitle: const Text(
                      'Gửi đều mỗi tháng thì sau vài năm có bao nhiêu?',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      context.push(
                        '/tong-quan/bao-cao/lai-kep',
                        extra: totalValue(assets),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    leading: const Icon(Icons.currency_exchange_rounded),
                    title: const Text('Giá vàng & tỷ giá'),
                    subtitle: const Text(
                      'Giá vàng SJC, DOJI, PNJ và tỷ giá Vietcombank',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      context.push('/thi-truong');
                    },
                  ),
                ),
                const SizedBox(height: 28),
                const SectionHeader(title: 'Thống kê theo tháng'),
                _MonthlyCard(summaries: monthlySummaries(transactions, now)),
              ],
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Báo cáo')),
      body: body,
    );
  }

  void _editTargets(UserPreferences preferences) {
    HapticFeedback.selectionClick();
    context.push(
      '/tong-quan/bao-cao/ty-trong',
      extra: preferences.targetAllocation,
    );
  }
}

/// Chức năng: so tỷ trọng hiện tại với tỷ trọng mục tiêu, cảnh báo loại
/// tài sản đang lệch quá 5 điểm %.
class _AllocationTargetCard extends StatelessWidget {
  const _AllocationTargetCard({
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
          title: 'Chưa đặt tỷ trọng mục tiêu',
          message: 'Vd. muốn giữ 40% vàng, 60% tiết kiệm. App sẽ báo khi '
              'danh mục lệch khỏi tỷ lệ này.',
          actionLabel: 'Đặt tỷ trọng',
          onAction: onEdit,
        ),
      );
    }
    if (drifts.isEmpty) {
      return const Card(
        child: EmptyState(
          icon: Icons.account_balance_wallet_outlined,
          title: 'Chưa có tài sản nào',
          message: 'Thêm tài sản để so với tỷ trọng mục tiêu.',
        ),
      );
    }

    final offCount = drifts.where((d) => d.isOff()).length;
    String fmt(double v) => v.toStringAsFixed(0);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    offCount > 0
                        ? '$offCount loại tài sản đang lệch quá 5 điểm % '
                            'so với mục tiêu. Cân nhắc cân bằng lại.'
                        : 'Danh mục đang sát tỷ trọng mục tiêu.',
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
          for (final d in drifts) ...[
            const Divider(height: 1),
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
                        child: Text(
                          d.type.label,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      Text(
                        'Hiện ${fmt(d.currentPercent)}% · '
                        'Mục tiêu ${d.targetPercent}%',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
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
                          ? 'Nhiều hơn mục tiêu ${fmt(d.diff)} điểm %'
                          : 'Ít hơn mục tiêu ${fmt(-d.diff)} điểm %',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.tertiary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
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

/// Chức năng: biểu đồ tăng trưởng tổng tài sản theo 7/30/90 ngày.
class _GrowthCard extends StatefulWidget {
  const _GrowthCard({
    required this.history,
    required this.currentTotal,
    required this.now,
  });

  final List<NetWorthPoint> history;
  final int currentTotal;
  final DateTime now;

  @override
  State<_GrowthCard> createState() => _GrowthCardState();
}

class _GrowthCardState extends State<_GrowthCard> {
  int _days = 30;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final appColors = AppColors.of(context);
    final series = growthSeries(
      widget.history,
      widget.now,
      _days,
      currentTotal: widget.currentTotal,
    );

    final first = series.first.total;
    final change = widget.currentTotal - first;
    final rate = first > 0 ? change / first : null;
    final changeColor = change < 0 ? appColors.loss : appColors.gain;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<int>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: 7, label: Text('7 ngày')),
                ButtonSegment(value: 30, label: Text('30 ngày')),
                ButtonSegment(value: 90, label: Text('90 ngày')),
              ],
              selected: {_days},
              onSelectionChanged: (value) {
                HapticFeedback.selectionClick();
                setState(() => _days = value.first);
              },
            ),
            const SizedBox(height: 16),
            Text(
              formatVnd(widget.currentTotal),
              style: theme.textTheme.headlineSmall,
            ),
            if (series.length >= 2) ...[
              const SizedBox(height: 2),
              Row(
                children: [
                  Icon(
                    change < 0
                        ? Icons.trending_down_rounded
                        : Icons.trending_up_rounded,
                    size: 18,
                    color: changeColor,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      '${formatSignedVnd(change)}'
                      '${rate == null ? '' : ' (${formatSignedPercent(rate)})'}'
                      ' trong ${series.length} ngày',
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
                  'Biểu đồ sẽ hiện từ ngày thứ hai. Mỗi ngày bạn thêm hoặc '
                  'cập nhật tài sản, app ghi lại tổng tài sản của ngày đó.',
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
                    'Hôm nay',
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

/// Chức năng: lãi/lỗ của từng tài sản so với tiền gốc đã bỏ vào.
class _ProfitCard extends StatelessWidget {
  const _ProfitCard({required this.items});

  final List<AssetProfit> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final appColors = AppColors.of(context);

    if (items.isEmpty) {
      return const Card(
        child: EmptyState(
          icon: Icons.account_balance_wallet_outlined,
          title: 'Chưa có tài sản nào',
          message: 'Thêm tài sản để xem lãi/lỗ của từng khoản.',
        ),
      );
    }

    var totalProfit = 0;
    var totalInvested = 0;
    for (final item in items) {
      totalProfit += item.profit;
      totalInvested += item.invested;
    }
    final totalRate = totalInvested > 0 ? totalProfit / totalInvested : null;
    Color colorOf(int v) => v < 0 ? appColors.loss : appColors.gain;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tổng lãi/lỗ',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        formatSignedVnd(totalProfit),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: colorOf(totalProfit),
                        ),
                      ),
                    ],
                  ),
                ),
                if (totalRate != null)
                  _RateBadge(
                    text: formatSignedPercent(totalRate),
                    color: colorOf(totalProfit),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              'Lãi/lỗ là phần giá trị tăng/giảm do cập nhật giá (vàng, '
              'cổ phiếu, lãi tiết kiệm…), không tính tiền bạn tự nạp hoặc rút.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          for (final item in items) ...[
            const Divider(height: 1),
            ListTile(
              leading: AssetTypeIcon(type: item.asset.type),
              title: Text(
                item.asset.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text('Gốc ${formatVnd(item.invested)}'),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatSignedVnd(item.profit),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colorOf(item.profit),
                    ),
                  ),
                  if (item.rate != null)
                    Text(
                      formatSignedPercent(item.rate!),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorOf(item.profit),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RateBadge extends StatelessWidget {
  const _RateBadge({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 1.5),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge
            ?.copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Chức năng: thống kê tiền vào, tiền ra, chênh lệch giá 6 tháng gần nhất.
class _MonthlyCard extends StatelessWidget {
  const _MonthlyCard({required this.summaries});

  final List<MonthSummary> summaries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final appColors = AppColors.of(context);
    final inColor = colors.primary;
    final outColor = colors.tertiary;

    Widget legend(Color color, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, color: color),
        const SizedBox(width: 6),
        Text(label, style: theme.textTheme.labelMedium),
      ],
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 16,
                  children: [
                    legend(inColor, 'Tiền vào'),
                    legend(outColor, 'Tiền ra'),
                  ],
                ),
                const SizedBox(height: 12),
                if (summaries.every((s) => s.inflow == 0 && s.outflow == 0))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      'Chưa có khoản nạp/rút nào trong 6 tháng qua. '
                      'Biểu đồ chỉ tính tiền thật vào/ra, không tính cập nhật giá.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                MonthlyBarChart(
                  bars: [
                    for (final s in summaries)
                      MonthBar(
                        label: 'T${s.month.month}',
                        inflow: s.inflow,
                        outflow: s.outflow,
                      ),
                  ],
                  inColor: inColor,
                  outColor: outColor,
                  gridColor: colors.outlineVariant,
                  labelStyle: theme.textTheme.labelSmall!.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          // Bảng chi tiết, tháng mới nhất lên đầu.
          for (final s in summaries.reversed) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Tháng ${s.month.month}/${s.month.year}',
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      Text(
                        formatSignedVnd(s.totalChange),
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: s.totalChange < 0
                              ? appColors.loss
                              : appColors.gain,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (s.inflow == 0 && s.outflow == 0 && s.priceChange == 0)
                    const _MonthRow(label: 'Không có giao dịch', value: '')
                  else ...[
                    _MonthRow(label: 'Tiền vào', value: formatVnd(s.inflow)),
                    _MonthRow(label: 'Tiền ra', value: formatVnd(s.outflow)),
                    _MonthRow(
                      label: 'Chênh lệch giá',
                      value: formatSignedVnd(s.priceChange),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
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
