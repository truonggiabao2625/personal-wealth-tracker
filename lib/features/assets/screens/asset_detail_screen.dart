import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/asset.dart';
import '../../../data/models/asset_transaction.dart';
import '../../../data/models/report.dart';
import '../../../data/repositories/asset_repository.dart';
import '../../../data/repositories/transaction_repository.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/responsive_center.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/stream_view.dart';
import '../../../shared/widgets/skeleton.dart';
import '../../reports/widgets/report_charts.dart';
import '../../transactions/widgets/transaction_tile.dart';
import '../widgets/asset_type_style.dart';
import '../widgets/gold_price_card.dart';
import '../../../l10n/l10n.dart';

/// Chi tiết một tài sản: giá trị, lãi/lỗ, biểu đồ giá trị qua các lần
/// thay đổi và toàn bộ giao dịch của riêng tài sản này.
/// [initial] là tài sản lúc bấm mở, dùng để hiện ngay trong lúc tải.
class AssetDetailScreen extends StatefulWidget {
  const AssetDetailScreen({
    super.key,
    required this.initial,
    this.assets,
    this.transactions,
  });

  final Asset initial;

  /// Nguồn dữ liệu thay cho Firestore, dùng khi viết test.
  final Stream<List<Asset>>? assets;
  final Stream<List<AssetTransaction>>? transactions;

  @override
  State<AssetDetailScreen> createState() => _AssetDetailScreenState();
}

class _AssetDetailScreenState extends State<AssetDetailScreen> {
  late Asset _asset = widget.initial;
  List<AssetTransaction>? _transactions;
  bool _hasError = false;
  bool _deleted = false;
  bool _closing = false;
  final _subscriptions = <StreamSubscription<Object?>>[];

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Chạy lại khi màn nằm trên (vd. màn sửa) vừa đóng.
    ModalRoute.isCurrentOf(context);
    _closeIfDeleted();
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
      (widget.assets ?? assetRepository.watchAll()).listen(
        _onAssets,
        onError: onError,
      ),
      (widget.transactions ?? transactionRepository.watchAll()).listen(
        (all) => setState(() {
          _transactions = [
            for (final t in all)
              if (t.assetId == widget.initial.id) t,
          ];
        }),
        onError: onError,
      ),
    ]);
  }

  void _onAssets(List<Asset> assets) {
    for (final asset in assets) {
      if (asset.id == widget.initial.id) {
        setState(() => _asset = asset);
        return;
      }
    }
    setState(() => _deleted = true);
    _closeIfDeleted();
  }

  /// Tài sản đã bị xóa thì đóng màn chi tiết. Nếu màn sửa còn nằm trên thì
  /// chờ nó tự đóng trước, vì `pop` luôn đóng màn trên cùng.
  void _closeIfDeleted() {
    if (!_deleted || _closing) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    _closing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.pop();
    });
  }

  void _retry() {
    setState(() => _hasError = false);
    _subscribe();
  }

  @override
  void dispose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    super.dispose();
  }

  void _addTransaction(TransactionType type) {
    HapticFeedback.lightImpact();
    context.push(
      Uri(
        path: '/tong-quan/giao-dich/them',
        queryParameters: {'taiSan': _asset.id, 'loai': type.name},
      ).toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final transactions = _transactions;
    final asset = _asset;

    Widget body;
    if (_hasError) {
      body = LoadErrorView(onRetry: _retry);
    } else if (transactions == null) {
      body = const SkeletonList(hero: true, rows: 4);
    } else {
      final profit = profitByAsset([asset], transactions).first;
      body = ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          ResponsiveCenter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _HeaderCard(asset: asset, profit: profit),
                const SizedBox(height: 14),
                if (asset.type == AssetType.gold) ...[
                  GoldPriceCard(asset: asset),
                  const SizedBox(height: 14),
                ],
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () =>
                            _addTransaction(TransactionType.deposit),
                        icon: const Icon(Icons.south_west_rounded),
                        label: Text(t.txDeposit),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: asset.value > 0
                            ? () => _addTransaction(TransactionType.withdraw)
                            : null,
                        icon: const Icon(Icons.north_east_rounded),
                        label: Text(t.txWithdraw),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                SectionHeader(title: t.valueHistory),
                _HistoryCard(points: assetValueHistory(asset, transactions)),
                const SizedBox(height: 28),
                SectionHeader(title: t.transactionsCount(transactions.length)),
                if (transactions.isEmpty)
                  Card(
                    child: EmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: t.noTransactionsYet,
                      message:
                          t.assetNoTxHint,
                    ),
                  )
                else
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (var i = 0; i < transactions.length; i++) ...[
                          if (i > 0) const Divider(indent: 72),
                          TransactionTile(item: transactions[i]),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(asset.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: t.editAsset,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              HapticFeedback.selectionClick();
              context.push('/tai-san/sua', extra: asset);
            },
          ),
        ],
      ),
      body: body,
    );
  }
}

/// Giá trị hiện tại, tiền gốc và lãi/lỗ của tài sản.
class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.asset, required this.profit});

  final Asset asset;
  final AssetProfit profit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final appColors = AppColors.of(context);
    final muted = colors.onSurfaceVariant;
    final profitColor = profit.profit < 0 ? appColors.loss : appColors.gain;
    final rate = profit.rate;

    Widget stat(String label, String value, [Color? color]) {
      return Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(color: muted),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: theme.textTheme.titleSmall?.copyWith(color: color),
              ),
            ),
          ],
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AssetTypeIcon(type: asset.type),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(asset.type.label, style: theme.textTheme.titleSmall),
                      Text(
                        t.updatedWhen(
                          formatRelativeDate(
                            asset.updatedAt,
                            DateTime.now(),
                          ).toLowerCase(),
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              t.currentValue,
              style: theme.textTheme.labelMedium?.copyWith(color: muted),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                formatVnd(asset.value),
                style: theme.textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                stat(t.principal, formatVnd(profit.invested)),
                const SizedBox(width: 12),
                stat(
                  t.profitLoss,
                  '${formatSignedVnd(profit.profit)}'
                      '${rate == null ? '' : ' (${formatSignedPercent(rate)})'}',
                  profit.profit == 0 ? null : profitColor,
                ),
              ],
            ),
            if (asset.note.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                asset.note,
                style: theme.textTheme.bodyMedium?.copyWith(color: muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Biểu đồ giá trị tài sản sau từng giao dịch.
class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.points});

  final List<NetWorthPoint> points;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: colors.onSurfaceVariant,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: points.length < 2
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  t.assetChartEmpty,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GrowthLineChart(
                    values: [for (final p in points) p.total],
                    lineColor: colors.primary,
                    endColor: colors.tertiary,
                    gridColor: colors.outlineVariant,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(formatDate(points.first.date), style: labelStyle),
                      const Spacer(),
                      Text(t.now, style: labelStyle),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}
