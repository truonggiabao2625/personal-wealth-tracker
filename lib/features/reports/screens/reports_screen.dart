import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/asset.dart';
import '../../../data/models/asset_transaction.dart';
import '../../../data/models/report.dart';
import '../../../data/repositories/asset_repository.dart';
import '../../../data/repositories/net_worth_repository.dart';
import '../../../data/repositories/transaction_repository.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/responsive_center.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/stream_view.dart';
import '../../assets/widgets/asset_type_style.dart';
import '../widgets/report_charts.dart';

/// Số tiền có dấu: +1.000 ₫ / -1.000 ₫ / 0 ₫.
String _signedVnd(int value) =>
    value > 0 ? '+${formatVnd(value)}' : formatVnd(value);

/// Phần trăm có dấu, một chữ số thập phân: +12,5%.
String _signedPercent(double rate) {
  final text = (rate * 100).abs().toStringAsFixed(1).replaceAll('.', ',');
  if (rate > 0) return '+$text%';
  if (rate < 0) return '-$text%';
  return '$text%';
}

/// Màn báo cáo: tăng trưởng tài sản, lãi/lỗ từng tài sản, thống kê theo tháng.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  List<Asset>? _assets;
  List<AssetTransaction>? _transactions;
  List<NetWorthPoint>? _history;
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

    Widget body;
    if (_hasError) {
      body = const LoadErrorView();
    } else if (assets == null || transactions == null || history == null) {
      body = const Center(child: CircularProgressIndicator());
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
                      '${_signedVnd(change)}'
                      '${rate == null ? '' : ' (${_signedPercent(rate)})'}'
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
                        _signedVnd(totalProfit),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: colorOf(totalProfit),
                        ),
                      ),
                    ],
                  ),
                ),
                if (totalRate != null)
                  _RateBadge(
                    text: _signedPercent(totalRate),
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
                    _signedVnd(item.profit),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colorOf(item.profit),
                    ),
                  ),
                  if (item.rate != null)
                    Text(
                      _signedPercent(item.rate!),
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
                        _signedVnd(s.totalChange),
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
                      value: _signedVnd(s.priceChange),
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
