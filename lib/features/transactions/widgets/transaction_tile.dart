import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/asset_transaction.dart';

/// Màu, icon và dấu của một giao dịch: nạp xanh, rút đỏ, điều chỉnh giá
/// theo chiều tăng/giảm.
({Color color, IconData icon, String amountText}) _styleOf(
  BuildContext context,
  AssetTransaction item,
) {
  final appColors = AppColors.of(context);
  final positive = item.signedAmount >= 0;
  final IconData icon;
  switch (item.type) {
    case TransactionType.deposit:
      icon = Icons.south_west_rounded;
    case TransactionType.withdraw:
      icon = Icons.north_east_rounded;
    case TransactionType.adjust:
      icon = positive ? Icons.trending_up_rounded : Icons.trending_down_rounded;
  }
  return (
    color: positive ? appColors.gain : appColors.loss,
    icon: icon,
    amountText: '${positive ? '+' : '−'}${formatVnd(item.signedAmount.abs())}',
  );
}

/// Một dòng giao dịch: icon vào/ra, tên tài sản, ghi chú, số tiền có dấu.
/// Dùng ở màn Tổng quan và Lịch sử giao dịch; bấm vào để xem chi tiết.
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.item,
    this.showDate = true,
    this.onTap,
  });

  final AssetTransaction item;
  final bool showDate;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = _styleOf(context, item);
    final color = style.color;

    final details = [
      item.note.isNotEmpty ? item.note : item.type.label,
      if (showDate) formatRelativeDate(item.date, DateTime.now()),
    ].join(' · ');

    return ListTile(
      minVerticalPadding: 10,
      onTap: onTap ??
          () {
            HapticFeedback.selectionClick();
            showTransactionDetailSheet(context, item);
          },
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          shape: BoxShape.circle,
        ),
        child: Icon(style.icon, color: color, size: 20),
      ),
      title: Text(item.assetName, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(details, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Text(
        style.amountText,
        style: theme.textTheme.titleSmall?.copyWith(color: color),
      ),
    );
  }
}

/// Bottom sheet hiển thị đầy đủ thông tin của một giao dịch.
void showTransactionDetailSheet(BuildContext context, AssetTransaction item) {
  final theme = Theme.of(context);
  final colors = theme.colorScheme;
  final style = _styleOf(context, item);
  final color = style.color;

  showModalBottomSheet<void>(
    context: context,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(style.icon, color: color),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.type.label,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        style.amountText,
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(color: color),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: colors.surfaceContainer,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Column(
                children: [
                  _DetailRow(label: 'Tài sản', value: item.assetName),
                  const Divider(),
                  _DetailRow(label: 'Ngày giao dịch', value: formatDate(item.date)),
                  if (item.note.isNotEmpty) ...[
                    const Divider(),
                    _DetailRow(label: 'Ghi chú', value: item.note),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
