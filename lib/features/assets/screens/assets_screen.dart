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
import '../../../shared/widgets/live_data_mixin.dart';
import '../../../shared/widgets/page_list.dart';
import '../../../shared/widgets/search_field.dart';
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

class _AssetsScreenState extends State<AssetsScreen> with LiveDataMixin {
  /// null nghĩa là đang tải.
  List<Asset>? _assets;

  /// Giao dịch để tính lãi/lỗ từng tài sản. Đây là nguồn phụ: chưa có thì
  /// thẻ tài sản chỉ ẩn dòng lãi/lỗ.
  List<AssetTransaction> _transactions = const [];

  /// Loại đang lọc; null nghĩa là "Tất cả".
  AssetType? _filter;
  _AssetSort _sort = _AssetSort.valueDesc;
  bool _searching = false;
  final _searchController = TextEditingController();

  @override
  void listenToData() {
    listen(assetRepository.watchAll(), (data) => _assets = data);
    listen(
      transactionRepository.watchAll(),
      (data) => _transactions = data,
      onError: () {},
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _setFilter(AssetType? type) {
    HapticFeedback.selectionClick();
    setState(() => _filter = type);
  }

  void _toggleSearch() {
    HapticFeedback.selectionClick();
    setState(() {
      _searching = !_searching;
      _searchController.clear();
    });
  }

  void _clearFilters() {
    setState(() {
      _filter = null;
      _searchController.clear();
    });
  }

  void _addAsset() {
    HapticFeedback.lightImpact();
    context.push('/tai-san/them');
  }

  /// Danh sách cần hiện: lọc theo loại và từ khóa, rồi sắp xếp.
  List<Asset> _filterAndSort(List<Asset> all) {
    final key = searchKey(_searchController.text);
    final result = all.where((asset) {
      if (_filter != null && asset.type != _filter) return false;
      return searchKey(asset.name).contains(key) ||
          searchKey(asset.note).contains(key) ||
          searchKey(asset.type.label).contains(key);
    }).toList();

    switch (_sort) {
      case _AssetSort.valueDesc:
        result.sort((a, b) => b.value.compareTo(a.value));
      case _AssetSort.recent:
        result.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      case _AssetSort.nameAsc:
        result.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final all = _assets;
    if (loadFailed || all == null) {
      return Scaffold(
        appBar: AppBar(title: Text(t.navAssets)),
        body: loadingOrError(),
      );
    }

    final shown = _filterAndSort(all);
    final total = totalValue(all);
    // Tra lãi/lỗ theo id tài sản.
    final profits = {
      for (final p in profitByAsset(all, _transactions)) p.asset.id: p,
    };

    return Scaffold(
      appBar: _buildAppBar(),
      // Chưa có tài sản thì nút ở giữa màn hình đã đủ, không lặp lại.
      floatingActionButton: all.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: _addAsset,
              icon: const Icon(Icons.add_rounded),
              label: Text(t.addAsset),
            ),
      body: PageList(
        onRefresh: refresh,
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: _buildSummary(shown, total),
          ),
          _buildTypeChips(all),
          const SizedBox(height: 16),
          if (all.isEmpty)
            EmptyState(
              icon: Icons.account_balance_wallet_outlined,
              title: t.noAssetsYet,
              message: t.noAssetsHint,
              actionLabel: t.addAsset,
              onAction: _addAsset,
            )
          else if (shown.isEmpty)
            EmptyState(
              icon: Icons.account_balance_wallet_outlined,
              title: t.noMatchingAssets,
              message: t.noMatchHint,
              actionLabel: t.viewAll,
              onAction: _clearFilters,
            ),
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
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: _searching
          ? SearchField(
              controller: _searchController,
              hint: t.searchAssetsHint,
              onChanged: () => setState(() {}),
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
          icon: Icon(_searching ? Icons.close_rounded : Icons.search_rounded),
          onPressed: _toggleSearch,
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
    );
  }

  /// Tổng giá trị các tài sản đang hiện; [total] là tổng của cả danh mục.
  Widget _buildSummary(List<Asset> shown, int total) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final filter = _filter;
    final shownTotal = totalValue(shown);
    final percent = total == 0 ? 0 : (shownTotal * 100 / total).round();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    filter == null ? t.totalValue : t.totalOfType(filter.label),
                    style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                  ),
                ),
                if (filter != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: filter.color(context).withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      t.percentOfPortfolio('$percent'),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: filter.color(context),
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
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
          ],
        ),
      ),
    );
  }

  /// Hàng nút lọc theo loại; chỉ hiện các loại đang có tài sản.
  Widget _buildTypeChips(List<Asset> all) {
    final types = [for (final entry in allocationByType(all)) entry.key];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        spacing: 8,
        children: [
          ChoiceChip(
            label: Text(t.allCount(all.length)),
            selected: _filter == null,
            onSelected: (_) => _setFilter(null),
          ),
          for (final type in types)
            ChoiceChip(
              avatar: Icon(type.icon, size: 18),
              label: Text(
                '${type.label} (${all.where((a) => a.type == type).length})',
              ),
              selected: _filter == type,
              onSelected: (_) => _setFilter(type),
            ),
        ],
      ),
    );
  }
}

/// Thẻ một tài sản; bấm vào để xem chi tiết.
class _AssetCard extends StatelessWidget {
  const _AssetCard({required this.asset, required this.total, this.profit});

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
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: muted,
                          ),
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
    final isLoss = profit.profit < 0;
    final color = AppColors.of(context).forAmount(profit.profit);
    final amount = formatProfit(profit.profit, profit.rate);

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
              isLoss ? t.lossLine(amount) : t.profitLine(amount),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: color, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
