import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/asset_transaction.dart';
import '../../../data/repositories/transaction_repository.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/responsive_center.dart';
import '../../../shared/widgets/stream_view.dart';
import '../widgets/transaction_tile.dart';
import '../../../l10n/l10n.dart';

/// TV2: lịch sử giao dịch nạp/rút, nhóm theo ngày; lọc theo loại, theo
/// tháng và tìm theo tên tài sản hoặc ghi chú.
/// Dữ liệu đọc từ Firestore `users/{uid}/transactions`, mới nhất lên đầu.
class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key, this.watch});

  /// Nguồn dữ liệu thay cho Firestore, dùng khi viết test.
  final Stream<List<AssetTransaction>> Function()? watch;

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  TransactionType? _filter;

  /// Tháng đang lọc (ngày 1 của tháng); null là mọi tháng.
  DateTime? _month;
  bool _searching = false;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
      _month = null;
      _searching = false;
      _searchController.clear();
    });
  }

  Future<void> _onRefresh() async {
    HapticFeedback.lightImpact();
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return StreamView<List<AssetTransaction>>(
      create: widget.watch ?? transactionRepository.watchAll,
      title: t.transactionHistory,
      builder: _buildLoaded,
    );
  }

  Widget _buildLoaded(BuildContext context, List<AssetTransaction> all) {
    final now = DateTime.now();

    final month = _month;
    final matched = filterTransactions(
      all,
      query: _searchController.text,
      month: month,
    );

    // Tiền vào/ra của tháng đang chọn (mặc định tháng này), chỉ tính nạp
    // và rút, không tính điều chỉnh giá.
    var monthIn = 0;
    var monthOut = 0;
    for (final item in filterTransactions(all, month: month ?? now)) {
      if (item.type == TransactionType.deposit) {
        monthIn += item.amount;
      } else if (item.type == TransactionType.withdraw) {
        monthOut += item.amount;
      }
    }
    String flowLabel(String thisMonth, String label) =>
        month == null ? thisMonth : '$label ${month.month}/${month.year}';

    // Số trên nút lọc theo loại đếm trong kết quả đang tìm.
    final counts = <TransactionType, int>{};
    for (final item in matched) {
      counts[item.type] = (counts[item.type] ?? 0) + 1;
    }
    final depositCount = counts[TransactionType.deposit] ?? 0;
    final withdrawCount = counts[TransactionType.withdraw] ?? 0;
    final adjustCount = counts[TransactionType.adjust] ?? 0;

    final items = _filter == null
        ? matched
        : matched.where((item) => item.type == _filter).toList();
    final hasFilter = _filter != null || month != null || _searching;
    final hasAdjust = all.any((item) => item.type == TransactionType.adjust);

    // Nhóm giao dịch theo nhãn ngày ("Hôm nay", "Hôm qua", dd/MM/yyyy).
    final groups = <String, List<AssetTransaction>>{};
    for (final item in items) {
      groups
          .putIfAbsent(formatRelativeDate(item.date, now), () => [])
          .add(item);
    }

    final theme = Theme.of(context);
    final appColors = AppColors.of(context);
    final netMonth = monthIn - monthOut;

    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: t.searchTransactionsHint,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (_) => setState(() {}),
              )
            : Text(t.transactionHistory),
        actions: [
          if (all.isNotEmpty || _searching)
            IconButton(
              tooltip: _searching ? t.closeSearch : t.search,
              icon: Icon(
                _searching ? Icons.close_rounded : Icons.search_rounded,
              ),
              onPressed: _toggleSearch,
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          HapticFeedback.lightImpact();
          context.push('/tong-quan/giao-dich/them');
        },
        icon: const Icon(Icons.add_rounded),
        label: Text(t.addTransaction),
      ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            ResponsiveCenter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Đang tìm thì ẩn phần tổng để kết quả hiện ngay bên dưới.
                  if (!_searching) ...[
                    Row(
                      children: [
                        Expanded(
                          child: _FlowCard(
                            label: flowLabel(t.moneyInThisMonth, t.moneyIn),
                            amount: monthIn,
                            color: appColors.gain,
                            icon: Icons.south_west_rounded,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _FlowCard(
                            label: flowLabel(t.moneyOutThisMonth, t.moneyOut),
                            amount: monthOut,
                            color: appColors.loss,
                            icon: Icons.north_east_rounded,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              netMonth >= 0
                                  ? Icons.trending_up_rounded
                                  : Icons.trending_down_rounded,
                              size: 18,
                              color: netMonth >= 0
                                  ? appColors.gain
                                  : appColors.loss,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                flowLabel(t.netThisMonth, t.netFlow),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${netMonth >= 0 ? '+' : '−'}${formatVnd(netMonth.abs())}',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: netMonth >= 0
                                    ? appColors.gain
                                    : appColors.loss,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        if (all.isNotEmpty) ...[
                          _MonthMenu(
                            months: transactionMonths(all),
                            selected: month,
                            onSelected: (value) =>
                                setState(() => _month = value),
                          ),
                          const SizedBox(width: 8),
                        ],
                        ChoiceChip(
                          label: Text(t.allCount(matched.length)),
                          selected: _filter == null,
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            setState(() => _filter = null);
                          },
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          avatar: Icon(
                            Icons.south_west_rounded,
                            size: 18,
                            color: appColors.gain,
                          ),
                          label: Text('${t.txDeposit} ($depositCount)'),
                          selected: _filter == TransactionType.deposit,
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            setState(() => _filter = TransactionType.deposit);
                          },
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          avatar: Icon(
                            Icons.north_east_rounded,
                            size: 18,
                            color: appColors.loss,
                          ),
                          label: Text('${t.txWithdraw} ($withdrawCount)'),
                          selected: _filter == TransactionType.withdraw,
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            setState(() => _filter = TransactionType.withdraw);
                          },
                        ),
                        if (hasAdjust) ...[
                          const SizedBox(width: 8),
                          ChoiceChip(
                            avatar: Icon(
                              Icons.show_chart_rounded,
                              size: 18,
                              color: theme.colorScheme.primary,
                            ),
                            label: Text('${t.txAdjust} ($adjustCount)'),
                            selected: _filter == TransactionType.adjust,
                            onSelected: (_) {
                              HapticFeedback.selectionClick();
                              setState(() => _filter = TransactionType.adjust);
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (groups.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: EmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: t.noMatchingTransactions,
                        message: hasFilter ? t.noMatchHint : t.noTxHint,
                        actionLabel: hasFilter ? t.viewAll : t.addTransaction,
                        onAction: hasFilter
                            ? _clearFilters
                            : () => context.push('/tong-quan/giao-dich/them'),
                      ),
                    )
                  else
                    for (final entry in groups.entries) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 22, 4, 8),
                        child: Text(
                          entry.key,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            for (var i = 0; i < entry.value.length; i++) ...[
                              if (i > 0) const Divider(indent: 72),
                              SwipeableTransactionTile(
                                item: entry.value[i],
                                showDate: false,
                              ),
                            ],
                          ],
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

/// Nút chọn tháng: bấm để mở danh sách các tháng có giao dịch.
class _MonthMenu extends StatelessWidget {
  const _MonthMenu({
    required this.months,
    required this.selected,
    required this.onSelected,
  });

  final List<DateTime> months;
  final DateTime? selected;
  final ValueChanged<DateTime?> onSelected;

  String _label(DateTime? month) =>
      month == null ? t.allMonths : t.monthYear(month.month, month.year);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // Bọc trong record vì PopupMenuButton không báo khi chọn giá trị null.
    return PopupMenuButton<(DateTime?,)>(
      tooltip: t.filterByMonth,
      initialValue: (selected,),
      onSelected: (value) {
        HapticFeedback.selectionClick();
        onSelected(value.$1);
      },
      itemBuilder: (context) => [
        for (final month in <DateTime?>[null, ...months])
          PopupMenuItem(value: (month,), child: Text(_label(month))),
      ],
      child: Chip(
        avatar: const Icon(Icons.calendar_month_rounded, size: 18),
        backgroundColor: selected == null ? null : colors.tertiaryContainer,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_label(selected)),
            const Icon(Icons.arrow_drop_down_rounded, size: 18),
          ],
        ),
      ),
    );
  }
}

class _FlowCard extends StatelessWidget {
  const _FlowCard({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
  });

  final String label;
  final int amount;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                formatVnd(amount),
                style: theme.textTheme.titleMedium?.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
