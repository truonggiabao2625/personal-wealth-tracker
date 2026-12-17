import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/l10n.dart';

/// Dải cảnh báo khi danh mục lệch khỏi tỷ trọng mục tiêu; bấm để xem
/// chi tiết trong Báo cáo. Không lệch thì không hiện gì.
class DriftWarning extends StatelessWidget {
  const DriftWarning({super.key, required this.offCount});

  final int offCount;

  @override
  Widget build(BuildContext context) {
    if (offCount == 0) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: colors.tertiaryContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(color: colors.tertiary),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            context.push('/tong-quan/bao-cao');
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: colors.tertiary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    t.driftWarning(offCount),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onTertiaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: colors.onTertiaryContainer,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
