import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/asset_transaction.dart';
import '../../../data/repositories/transaction_repository.dart';
import '../../../shared/widgets/divided_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/live_data_mixin.dart';
import '../../../shared/widgets/page_list.dart';
import '../../../shared/widgets/search_field.dart';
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

class _TransactionsScreenState extends State<TransactionsScreen>
    with LiveDataMixin {
  /// null nghĩa là đang tải.
  List<AssetTransaction>? _transactions;

  /// Loại đang lọc; null là mọi loại.
  TransactionType? _filter;

  /// Tháng đang lọc (ngày 1 của tháng); null là mọi tháng.
  DateTime? _month;
  bool _searching = false;
  final _searchController = TextEditingController();

  @override
  void listenToData() {
    final watch = widget.watch ?? transactionRepository.watchAll;
    listen(watch(), (data) => _transactions = data);
  }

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

  void _addTransaction() {
    HapticFeedback.lightImpact();
    context.push('/tong-quan/giao-dich/them');
  }

  @override
  Widget build(BuildContext context) {
    final all = _transactions;
    if (loadFailed || all == null) {
      return Scaffold(
        appBar: AppBar(title: Text(t.transactionHistory)),
        body: loadingOrError(),
      );
    }

    // Lọc theo từ khóa và tháng trước, rồi mới lọc theo loại: số đếm trên
    // các nút loại lấy từ bước đầu.
    final matched = filterTransactions(
      all,
      query: _searchController.text,
      month: _month,
    );
    final shown = _filter == null
        ? matched
        : matched.where((item) => item.type == _filter).toList();

    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? SearchField(
                controller: _searchController,
                hint: t.searchTransactionsHint,
                onChanged: () => setState(() {}),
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
        onPressed: _addTransaction,
        icon: const Icon(Icons.add_rounded),
        label: Text(t.addTransaction),
      ),
      body: PageList(
        onRefresh: refresh,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          // Đang tìm thì ẩn phần tổng để kết quả hiện ngay bên dưới.
          if (!_searching) ...[
            _MonthFlow(transactions: all, month: _month),
            const SizedBox(height: 16),
          ],
          _buildFilters(all, matched),
          if (shown.isEmpty) _buildEmpty() else ..._buildDays(shown),
        ],
      ),
    );
  }

  /// Hàng nút lọc theo tháng và theo loại.
  Widget _buildFilters(
    List<AssetTransaction> all,
    List<AssetTransaction> matched,
  ) {
    final appColors = AppColors.of(context);

    Widget chip(TransactionType type, IconData icon, Color color) {
      final count = matched.where((item) => item.type == type).length;
      return ChoiceChip(
        avatar: Icon(icon, size: 18, color: color),
        label: Text('${type.label} ($count)'),
        selected: _filter == type,
        onSelected: (_) => _setFilter(type),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 8,
        children: [
          if (all.isNotEmpty)
            _MonthMenu(
              months: transactionMonths(all),
              selected: _month,
              onSelected: (month) => setState(() => _month = month),
            ),
          ChoiceChip(
            label: Text(t.allCount(matched.length)),
            selected: _filter == null,
            onSelected: (_) => _setFilter(null),
          ),
          chip(
            TransactionType.deposit,
            Icons.south_west_rounded,
            appColors.gain,
          ),
          chip(
            TransactionType.withdraw,
            Icons.north_east_rounded,
            appColors.loss,
          ),
          if (all.any((item) => item.type == TransactionType.adjust))
            chip(
              TransactionType.adjust,
              Icons.show_chart_rounded,
              Theme.of(context).colorScheme.primary,
            ),
        ],
      ),
    );
  }

  void _setFilter(TransactionType? type) {
    HapticFeedback.selectionClick();
    setState(() => _filter = type);
  }

  /// Không có gì để hiện: do bộ lọc, hoặc do chưa có giao dịch nào.
  Widget _buildEmpty() {
    final hasFilter = _filter != null || _month != null || _searching;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: EmptyState(
        icon: Icons.receipt_long_outlined,
        title: t.noMatchingTransactions,
        message: hasFilter ? t.noMatchHint : t.noTxHint,
        actionLabel: hasFilter ? t.viewAll : t.addTransaction,
        onAction: hasFilter ? _clearFilters : _addTransaction,
      ),
    );
  }

  /// Giao dịch gom theo ngày: mỗi ngày một tiêu đề và một thẻ.
  List<Widget> _buildDays(List<AssetTransaction> items) {
    final theme = Theme.of(context);
    final now = DateTime.now();

    // Khóa là nhãn ngày ("Hôm nay", "Hôm qua", dd/MM/yyyy). Map giữ thứ tự
    // thêm vào nên ngày mới nhất vẫn ở trên.
    final days = <String, List<AssetTransaction>>{};
    for (final item in items) {
      final day = formatRelativeDate(item.date, now);
      days.putIfAbsent(day, () => []).add(item);
    }

    return [
      for (final MapEntry(key: day, value: dayItems) in days.entries) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 22, 4, 8),
          child: Text(
            day,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        DividedCard(
          indent: 72,
          children: [
            for (final item in dayItems)
              SwipeableTransactionTile(item: item, showDate: false),
          ],
        ),
      ],
    ];
  }
}

/// Tiền vào, tiền ra và chênh lệch của tháng [month] (null là tháng này).
/// Chỉ tính nạp và rút, không tính điều chỉnh giá.
class _MonthFlow extends StatelessWidget {
  const _MonthFlow({required this.transactions, required this.month});

  final List<AssetTransaction> transactions;
  final DateTime? month;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = AppColors.of(context);
    final items = filterTransactions(
      transactions,
      month: month ?? DateTime.now(),
    );
    final moneyIn = sumOfType(items, TransactionType.deposit);
    final moneyOut = sumOfType(items, TransactionType.withdraw);
    final net = moneyIn - moneyOut;

    // "Tiền vào tháng này", hoặc "Tiền vào 11/2026" khi chọn một tháng.
    String label(String thisMonth, String name) =>
        month == null ? thisMonth : '$name ${month!.month}/${month!.year}';

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _FlowCard(
                label: label(t.moneyInThisMonth, t.moneyIn),
                amount: moneyIn,
                color: appColors.forAmount(moneyIn),
                icon: Icons.south_west_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _FlowCard(
                label: label(t.moneyOutThisMonth, t.moneyOut),
                amount: moneyOut,
                color: appColors.forAmount(-moneyOut),
                icon: Icons.north_east_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(trendIcon(net), size: 18, color: appColors.forAmount(net)),
                const SizedBox(width: 8),
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    children: [
                      Text(
                        label(t.netThisMonth, t.netFlow),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        formatSignedVnd(net),
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: appColors.forAmount(net),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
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
    return PopupMenuButton<DateTime>(
      tooltip: t.filterByMonth,
      itemBuilder: (context) => [
        // null là "Mọi tháng".
        for (final month in [null, ...months])
          CheckedPopupMenuItem(
            checked: month == selected,
            onTap: () {
              HapticFeedback.selectionClick();
              onSelected(month);
            },
            child: Text(_label(month)),
          ),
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

/// Ô tiền vào hoặc tiền ra.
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
