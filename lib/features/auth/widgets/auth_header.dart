import 'package:flutter/material.dart';

import '../../../shared/widgets/app_logo.dart';

/// Phần đầu các màn tài khoản: logo hoặc huy hiệu icon khối đen,
/// tiêu đề và mô tả.
class AuthHeader extends StatelessWidget {
  const AuthHeader({
    super.key,
    this.icon,
    required this.title,
    required this.subtitle,
  });

  /// Bỏ trống thì hiện logo app.
  final IconData? icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon == null)
          const AppLogo()
        else
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: BorderRadius.circular(8),
              // Khối đen với bóng cam đổ cứng, kiểu tối giản.
              boxShadow: [
                BoxShadow(color: colors.tertiary, offset: const Offset(6, 6)),
              ],
            ),
            child: Icon(icon, size: 32, color: colors.onPrimary),
          ),
        const SizedBox(height: 28),
        Text(title, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: colors.onSurfaceVariant,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}
