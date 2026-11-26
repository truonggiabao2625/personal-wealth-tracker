import 'package:flutter/material.dart';

/// Nút chính có trạng thái đang xử lý: khóa nút và hiện vòng xoay,
/// nhưng vẫn giữ màu vàng để không trông như bị lỗi.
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
      onPressed: loading ? null : onPressed,
      style: FilledButton.styleFrom(
        disabledBackgroundColor: colors.primary.withValues(alpha: 0.7),
        disabledForegroundColor: colors.onPrimary,
      ),
      child: loading
          ? SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: colors.onPrimary,
              ),
            )
          : Text(label),
    );
  }
}
