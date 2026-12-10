import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Nút chính có trạng thái đang xử lý: khóa nút và hiện vòng xoay,
/// nhưng vẫn giữ màu chính để không trông như bị lỗi.
class LoadingButton extends StatelessWidget {
  const LoadingButton({
    super.key,
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  final String label;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return FilledButton(
      onPressed: loading
          ? null
          : () {
              HapticFeedback.lightImpact();
              onPressed();
            },
      style: FilledButton.styleFrom(
        disabledBackgroundColor: colors.primary.withValues(alpha: 0.7),
        disabledForegroundColor: colors.onPrimary,
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        child: loading
            ? SizedBox(
                key: const ValueKey('loading'),
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: colors.onPrimary,
                ),
              )
            : Text(label, key: const ValueKey('label')),
      ),
    );
  }
}
