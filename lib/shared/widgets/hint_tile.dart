import 'package:flutter/material.dart';

/// Thẻ một dòng mời người dùng làm việc tiếp theo, bấm vào để mở. Dùng cho
/// phần đang trống trong một màn có nhiều phần; cả màn trống thì dùng
/// `EmptyState`.
class HintTile extends StatelessWidget {
  const HintTile({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String message;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: colors.onSurface, size: 22),
        ),
        title: Text(title, style: theme.textTheme.titleSmall),
        subtitle: Text(
          message,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}
