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
import '../../../shared/widgets/divided_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/live_data_mixin.dart';
import '../../../shared/widgets/page_list.dart';
import '../../../shared/widgets/section_header.dart';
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

class _AssetDetailScreenState extends State<AssetDetailScreen>
    with LiveDataMixin {
  late Asset _asset = widget.initial;

  /// Giao dịch của riêng tài sản này; null nghĩa là đang tải.
  List<AssetTransaction>? _transactions;
  bool _deleted = false;
  bool _closing = false;

  @override
  void listenToData() {
    final id = widget.initial.id;
    listen(widget.assets ?? assetRepository.watchAll(), (assets) {
      final found = assets.where((asset) => asset.id == id).firstOrNull;
      if (found != null) {
        _asset = found;
      } else {
        _deleted = true;
        _closeIfDeleted();
      }
    });
    listen(widget.transactions ?? transactionRepository.watchAll(), (all) {
      _transactions = all.where((item) => item.assetId == id).toList();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Chạy lại khi màn nằm trên (vd. màn sửa) vừa đóng.
    ModalRoute.isCurrentOf(context);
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
    final asset = _asset;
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
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    final asset = _asset;
    final transactions = _transactions;
    if (loadFailed || transactions == null) {
      return loadingOrError(const SkeletonList(hero: true, rows: 4));
    }

    return PageList(
      children: [
        _HeaderCard(
          asset: asset,
          profit: profitByAsset([asset], transactions).first,
        ),
        const SizedBox(height: 14),
        if (asset.type == AssetType.gold) ...[
          GoldPriceCard(asset: asset),
          const SizedBox(height: 14),
        ],
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _addTransaction(TransactionType.deposit),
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
              message: t.assetNoTxHint,
            ),
          )
        else
          DividedCard(
            indent: 72,
            children: [
              for (final item in transactions) TransactionTile(item: item),
            ],
          ),
      ],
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
    final muted = colors.onSurfaceVariant;
    final profitColor = AppColors.of(context).forAmount(profit.profit);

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
                  formatProfit(profit.profit, profit.rate),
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
