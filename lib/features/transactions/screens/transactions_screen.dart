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

/// TV2: lịch sử giao dịch nạp/rút, nhóm theo ngày, lọc theo loại (ghi số CN theo đề).
/// Dữ liệu đọc từ Firestore `users/{uid}/transactions`, mới nhất lên đầu.
class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  TransactionType? _filter;
  final Stream<List<AssetTransaction>> _stream =
      transactionRepository.watchAll();

  Future<void> _onRefresh() async {
    HapticFeedback.lightImpact();
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return StreamView<List<AssetTransaction>>(
      stream: _stream,
      title: 'Lịch sử giao dịch',
      builder: _buildLoaded,
    );
  }

  Widget _buildLoaded(BuildContext context, List<AssetTransaction> all) {
    final now = DateTime.now();

    // Đếm theo loại; tiền vào/ra trong tháng chỉ tính nạp và rút,
    // không tính điều chỉnh giá.
    final counts = <TransactionType, int>{};
    var monthIn = 0;
    var monthOut = 0;
    for (final item in all) {
      counts[item.type] = (counts[item.type] ?? 0) + 1;
      if (item.date.year == now.year && item.date.month == now.month) {
        if (item.type == TransactionType.deposit) {
          monthIn += item.amount;
        } else if (item.type == TransactionType.withdraw) {
          monthOut += item.amount;
        }
      }
    }
    final depositCount = counts[TransactionType.deposit] ?? 0;
    final withdrawCount = counts[TransactionType.withdraw] ?? 0;
    final adjustCount = counts[TransactionType.adjust] ?? 0;

    final items = _filter == null
        ? all
        : all.where((t) => t.type == _filter).toList();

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
      appBar: AppBar(title: const Text('Lịch sử giao dịch')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          HapticFeedback.lightImpact();
          context.push('/tong-quan/giao-dich/them');
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Thêm giao dịch'),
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
                  Row(
                    children: [
                      Expanded(
                        child: _FlowCard(
                          label: 'Tiền vào tháng này',
                          amount: monthIn,
                          color: appColors.gain,
                          icon: Icons.south_west_rounded,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _FlowCard(
                          label: 'Tiền ra tháng này',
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
                          Text(
                            'Chênh lệch tháng này',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const Spacer(),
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
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: Text('Tất cả (${all.length})'),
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
                          label: Text('Nạp thêm ($depositCount)'),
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
                          label: Text('Rút ra ($withdrawCount)'),
                          selected: _filter == TransactionType.withdraw,
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            setState(() => _filter = TransactionType.withdraw);
                          },
                        ),
                        if (adjustCount > 0) ...[
                          const SizedBox(width: 8),
                          ChoiceChip(
                            avatar: Icon(
                              Icons.show_chart_rounded,
                              size: 18,
                              color: theme.colorScheme.primary,
                            ),
                            label: Text('Điều chỉnh giá ($adjustCount)'),
                            selected: _filter == TransactionType.adjust,
                            onSelected: (_) {
                              HapticFeedback.selectionClick();
                              setState(
                                () => _filter = TransactionType.adjust,
                              );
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
                        title: 'Chưa có giao dịch phù hợp',
                        message: _filter == null
                            ? 'Bấm "Thêm giao dịch" để ghi lại dòng tiền.'
                            : 'Chưa có giao dịch thuộc mục này.',
                        actionLabel:
                            _filter == null ? 'Thêm giao dịch' : 'Xem tất cả',
                        onAction: _filter == null
                            ? () => context.push('/tong-quan/giao-dich/them')
                            : () => setState(() => _filter = null),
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
                              TransactionTile(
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
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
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
