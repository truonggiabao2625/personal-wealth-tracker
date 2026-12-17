import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/l10n.dart';

/// Hàng nút thao tác nhanh ngay trong tầm ngón tay cái.
class QuickActionsRow extends StatelessWidget {
  const QuickActionsRow({super.key});

  @override
  Widget build(BuildContext context) {
    // Bốn ô luôn cao bằng nhau, kể cả khi có ô phải thu nhỏ chữ.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          _QuickActionButton(
            icon: Icons.south_west_rounded,
            label: t.quickDeposit,
            onTap: () => context.push('/tong-quan/giao-dich/them?loai=deposit'),
          ),
          _QuickActionButton(
            icon: Icons.north_east_rounded,
            label: t.quickWithdraw,
            onTap: () =>
                context.push('/tong-quan/giao-dich/them?loai=withdraw'),
          ),
          _QuickActionButton(
            icon: Icons.add_rounded,
            label: t.addAsset,
            onTap: () => context.push('/tai-san/them'),
          ),
          _QuickActionButton(
            icon: Icons.insights_rounded,
            label: t.reports,
            onTap: () => context.push('/tong-quan/bao-cao'),
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Expanded(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            onTap();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 22, color: colors.tertiary),
                const SizedBox(height: 6),
                // Chữ to (cài đặt cỡ chữ của điện thoại) thì thu nhỏ cho
                // vừa ô thay vì cắt mất chữ.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: theme.textTheme.labelMedium,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
