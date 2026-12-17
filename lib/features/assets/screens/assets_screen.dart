import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/search_text.dart';
import '../../../data/models/asset.dart';
import '../../../data/models/asset_transaction.dart';
import '../../../data/models/report.dart';
import '../../../data/repositories/asset_repository.dart';
import '../../../data/repositories/transaction_repository.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/responsive_center.dart';
import '../../../shared/widgets/stream_view.dart';
import '../widgets/asset_type_style.dart';
import '../../../l10n/l10n.dart';

enum _AssetSort {
  valueDesc,
  recent,
  nameAsc;

  String get label => switch (this) {
    _AssetSort.valueDesc => t.sortValueDesc,
    _AssetSort.recent => t.sortRecent,
    _AssetSort.nameAsc => t.sortNameAsc,
  };
}

/// TV2: danh sách tài sản, thêm/sửa/xóa, phân loại, tìm kiếm và sắp xếp.
/// Dữ liệu đọc từ Firestore `users/{uid}/assets`, tự cập nhật khi thay đổi.
class AssetsScreen extends StatefulWidget {
  const AssetsScreen({super.key});

  @override
  State<AssetsScreen> createState() => _AssetsScreenState();
}

class _AssetsScreenState extends State<AssetsScreen> {
  /// Loại đang lọc; null nghĩa là "Tất cả".
  AssetType? _filter;
  _AssetSort _sort = _AssetSort.valueDesc;
  bool _searching = false;
  String _query = '';
  final _searchController = TextEditingController();

  /// Giao dịch để tính lãi/lỗ từng tài sản; chưa tải xong thì để trống
  /// (thẻ tài sản chỉ ẩn dòng lãi/lỗ, không chặn cả màn hình).
  List<AssetTransaction> _transactions = const [];
  StreamSubscription<List<AssetTransaction>>? _transactionsSub;

  @override
  void initState() {
    super.initState();
    _listenTransactions();
  }

  void _listenTransactions() {
    _transactionsSub?.cancel();
    _transactionsSub = transactionRepository.watchAll().listen(
          (v) => setState(() => _transactions = v),
          onError: (_) {},
        );
  }

  @override
  void dispose() {
    _transactionsSub?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    HapticFeedback.lightImpact();
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (mounted) setState(() {});
  }

  List<Asset> _applyFiltersAndSort(List<Asset> all) {
    final q = searchKey(_query);
    final filtered = all.where((a) {
      if (_filter != null && a.type != _filter) return false;
      if (q.isNotEmpty) {
        final matchName = searchKey(a.name).contains(q);
        final matchNote = searchKey(a.note).contains(q);
        final matchType = searchKey(a.type.label).contains(q);
        if (!matchName && !matchNote && !matchType) return false;
      }
      return true;
    }).toList();

    switch (_sort) {
      case _AssetSort.valueDesc:
        filtered.sort((a, b) => b.value.compareTo(a.value));
      case _AssetSort.recent:
        filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      case _AssetSort.nameAsc:
        filtered.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return StreamView<List<Asset>>(
      create: assetRepository.watchAll,
      onRetry: _listenTransactions,
      title: t.navAssets,
      builder: _buildLoaded,
    );
  }

  Widget _buildLoaded(BuildContext context, List<Asset> all) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final total = totalValue(all);
    final types = allocationByType(all).map((e) => e.key).toList();
    final countsByType = <AssetType, int>{};
    for (final a in all) {
      countsByType[a.type] = (countsByType[a.type] ?? 0) + 1;
    }
    final shown = _applyFiltersAndSort(all);
    final profits = {
      for (final p in profitByAsset(all, _transactions)) p.asset.id: p,
    };
    final shownTotal = totalValue(shown);
    final sharePercent = total == 0 ? 0 : (shownTotal * 100 / total).round();

    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: t.searchAssetsHint,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (v) => setState(() => _query = v),
              )
            : Text(t.navAssets),
        actions: [
          if (!_searching)
            IconButton(
              tooltip: t.goldAndRates,
              icon: const Icon(Icons.currency_exchange_rounded),
              onPressed: () {
                HapticFeedback.selectionClick();
                context.push('/thi-truong');
              },
            ),
          IconButton(
            tooltip: _searching ? t.closeSearch : t.search,
            icon: Icon(
              _searching ? Icons.close_rounded : Icons.search_rounded,
            ),
            onPressed: () {
              HapticFeedback.selectionClick();
              setState(() {
                _searching = !_searching;
                if (!_searching) {
                  _query = '';
                  _searchController.clear();
                }
              });
            },
          ),
          PopupMenuButton<_AssetSort>(
            tooltip: t.sort,
            icon: const Icon(Icons.sort_rounded),
            initialValue: _sort,
            onSelected: (value) {
              HapticFeedback.selectionClick();
              setState(() => _sort = value);
            },
            itemBuilder: (context) => [
              for (final option in _AssetSort.values)
                CheckedPopupMenuItem(
                  value: option,
                  checked: _sort == option,
                  child: Text(option.label),
                ),
            ],
          ),
        ],
      ),
      // Chưa có tài sản thì nút ở giữa màn hình đã đủ, không lặp lại.
      floatingActionButton: all.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () {
                HapticFeedback.lightImpact();
                context.push('/tai-san/them');
              },
              icon: const Icon(Icons.add_rounded),
              label: Text(t.addAsset),
            ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            ResponsiveCenter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Tổng giá trị theo bộ lọc hiện tại
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _filter == null
                                        ? t.totalValue
                                        : t.totalOfType(_filter!.label),
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                if (_filter != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _filter!
                                          .color(context)
                                          .withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      t.percentOfPortfolio('$sharePercent'),
                                      style:
                                          theme.textTheme.labelMedium?.copyWith(
                                        color: _filter!.color(context),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                formatVnd(shownTotal),
                                style: theme.textTheme.headlineMedium,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              t.assetsCountSorted(shown.length, _sort.label),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Lọc theo loại
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: Text(t.allCount(all.length)),
                          selected: _filter == null,
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            setState(() => _filter = null);
                          },
                        ),
                        for (final type in types) ...[
                          const SizedBox(width: 8),
                          ChoiceChip(
                            avatar: Icon(type.icon, size: 18),
                            label: Text(
                              '${type.label} (${countsByType[type] ?? 0})',
                            ),
                            selected: _filter == type,
                            onSelected: (_) {
                              HapticFeedback.selectionClick();
                              setState(() => _filter = type);
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (shown.isEmpty)
                    EmptyState(
                      icon: Icons.account_balance_wallet_outlined,
                      title: all.isEmpty
                          ? t.noAssetsYet
                          : t.noMatchingAssets,
                      message: all.isEmpty
                          ? t.noAssetsHint
                          : t.noMatchHint,
                      actionLabel:
                          all.isEmpty ? t.addAsset : t.viewAll,
                      onAction: all.isEmpty
                          ? () => context.push('/tai-san/them')
                          : () {
                              setState(() {
                                _filter = null;
                                _query = '';
                                _searchController.clear();
                              });
                            },
                    )
                  else
                    for (final asset in shown)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                        child: _AssetCard(
                          asset: asset,
                          total: total,
                          profit: profits[asset.id],
                        ),
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Thẻ một tài sản; bấm vào để sửa.
class _AssetCard extends StatelessWidget {
  const _AssetCard({
    required this.asset,
    required this.total,
    this.profit,
  });

  final Asset asset;
  final int total;

  /// Lãi/lỗ của tài sản; null hoặc bằng 0 thì không hiện.
  final AssetProfit? profit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = colors.onSurfaceVariant;
    final accent = asset.type.color(context);
    final ratio = total == 0 ? 0.0 : (asset.value / total).clamp(0.0, 1.0);
    final percent = (ratio * 100).round();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          context.push('/tai-san/chi-tiet', extra: asset);
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AssetTypeIcon(type: asset.type),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          asset.name,
                          style: theme.textTheme.titleSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${asset.type.label} · '
                          '${formatRelativeDate(asset.updatedAt, DateTime.now())}',
                          style: theme.textTheme.bodySmall?.copyWith(color: muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatVnd(asset.value),
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$percent%',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              // Dòng lãi/lỗ trải hết chiều ngang thẻ để chữ to vẫn đủ chỗ.
              if (profit != null && profit!.profit != 0)
                Padding(
                  padding: const EdgeInsets.only(left: 2, top: 6),
                  child: _ProfitLine(profit: profit!),
                ),
              if (asset.note.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  asset.note,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 4,
                  backgroundColor: colors.surfaceContainerHighest,
                  color: accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dòng lãi/lỗ nhỏ trên thẻ tài sản, vd. "Lãi +1.500.000 ₫ (+15,0%)".
class _ProfitLine extends StatelessWidget {
  const _ProfitLine({required this.profit});

  final AssetProfit profit;

  @override
  Widget build(BuildContext context) {
    final appColors = AppColors.of(context);
    final isLoss = profit.profit < 0;
    final color = isLoss ? appColors.loss : appColors.gain;
    final rate = profit.rate;

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(
            isLoss ? Icons.trending_down_rounded : Icons.trending_up_rounded,
            size: 16,
            color: color,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              '${isLoss ? t.lossLine(formatSignedVnd(profit.profit)) : t.profitLine(formatSignedVnd(profit.profit))}'
              '${rate == null ? '' : ' (${formatSignedPercent(rate)})'}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
