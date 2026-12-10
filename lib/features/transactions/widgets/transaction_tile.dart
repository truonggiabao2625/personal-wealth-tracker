import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/asset_transaction.dart';
import '../../../data/repositories/asset_repository.dart';
import '../../../data/repositories/firestore_helpers.dart';
import '../../../data/repositories/transaction_repository.dart';
import '../../../shared/widgets/form_helpers.dart';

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
      onTap:
          onTap ??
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

/// [TransactionTile] vuốt được: vuốt sang phải để sửa, sang trái để xóa.
/// Giao dịch điều chỉnh giá (tạo tự động) thì không vuốt được.
class SwipeableTransactionTile extends StatelessWidget {
  const SwipeableTransactionTile({
    super.key,
    required this.item,
    this.showDate = true,
  });

  final AssetTransaction item;
  final bool showDate;

  /// Luôn trả false: dòng trượt về chỗ cũ, còn việc xóa dòng khỏi danh sách
  /// để dữ liệu Firestore cập nhật lo (tránh lỗi dòng đã vuốt đi mà vẫn còn).
  Future<bool> _onSwipe(BuildContext context, DismissDirection dir) async {
    if (dir == DismissDirection.startToEnd) {
      HapticFeedback.selectionClick();
      context.push('/tong-quan/giao-dich/sua', extra: item);
      return false;
    }
    await _delete(context);
    return false;
  }

  Future<void> _delete(BuildContext context) async {
    // Xóa một lần nạp mà tiền đó đã rút ra sau này thì tài sản sẽ âm,
    // giống kiểm tra trong màn sửa giao dịch.
    try {
      final assets = await assetRepository.watchAll().first.timeout(
        const Duration(seconds: 5),
      );
      for (final asset in assets) {
        if (asset.id == item.assetId &&
            assetValueAfter(asset.value, before: item) < 0) {
          if (!context.mounted) return;
          showError(
            context,
            'Không xóa được: số tiền này đã được rút ra sau đó. '
            'Hãy xóa hoặc sửa giao dịch rút trước.',
          );
          return;
        }
      }
    } on Object {
      // Không đọc được tài sản thì vẫn để màn sửa giao dịch lo phần kiểm tra.
      if (!context.mounted) return;
      showError(context, 'Không tải được tài sản. Vui lòng thử lại.');
      return;
    }
    if (!context.mounted) return;
    final ok = await confirmDelete(
      context,
      '${item.type.label} ${formatVnd(item.amount)}',
    );
    if (!ok || !context.mounted) return;
    try {
      await transactionRepository.delete(item);
      if (context.mounted) showSaved(context, 'Đã xóa giao dịch');
    } on DataFailure catch (e) {
      if (context.mounted) showError(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tile = TransactionTile(item: item, showDate: showDate);
    if (!item.isCashFlow) return tile;
    final colors = Theme.of(context).colorScheme;

    Widget background(
      Alignment align,
      IconData icon,
      String label,
      Color bg,
      Color fg,
    ) {
      return Container(
        color: bg,
        alignment: align,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: fg),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(color: fg, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      );
    }

    return Semantics(
      customSemanticsActions: {
        const CustomSemanticsAction(label: 'Sửa giao dịch'): () =>
            _onSwipe(context, DismissDirection.startToEnd),
        const CustomSemanticsAction(label: 'Xóa giao dịch'): () =>
            _delete(context),
      },
      child: Dismissible(
        key: ValueKey('swipe-${item.id}'),
        confirmDismiss: (dir) => _onSwipe(context, dir),
        dismissThresholds: const {
          DismissDirection.startToEnd: 0.3,
          DismissDirection.endToStart: 0.3,
        },
        background: background(
          Alignment.centerLeft,
          Icons.edit_outlined,
          'Sửa',
          colors.primary,
          colors.onPrimary,
        ),
        secondaryBackground: background(
          Alignment.centerRight,
          Icons.delete_outline_rounded,
          'Xóa',
          colors.error,
          colors.onError,
        ),
        child: tile,
      ),
    );
  }
}

/// Bottom sheet hiển thị đầy đủ thông tin của một giao dịch.
void showTransactionDetailSheet(BuildContext context, AssetTransaction item) {
  // Context của màn bên dưới, dùng để mở màn sửa sau khi đóng sheet.
  final outerContext = context;
  final theme = Theme.of(context);
  final colors = theme.colorScheme;
  final style = _styleOf(context, item);
  final color = style.color;

  showModalBottomSheet<void>(
    context: context,
    builder: (context) => SafeArea(
      // Cuộn được để không bị tràn trên màn hình thấp hoặc khi xoay ngang.
      child: SingleChildScrollView(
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
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: color,
                        ),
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
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Column(
                children: [
                  _DetailRow(label: 'Tài sản', value: item.assetName),
                  const Divider(),
                  _DetailRow(
                    label: 'Ngày giao dịch',
                    value: formatDate(item.date),
                  ),
                  if (item.note.isNotEmpty) ...[
                    const Divider(),
                    _DetailRow(label: 'Ghi chú', value: item.note),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (item.isCashFlow)
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  outerContext.push('/tong-quan/giao-dich/sua', extra: item);
                },
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Sửa hoặc xóa giao dịch'),
              )
            else
              Text(
                'Giao dịch này được tạo tự động khi bạn sửa giá trị tài sản. '
                'Muốn thay đổi, hãy sửa giá trị trong mục Tài sản.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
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
