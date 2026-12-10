import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/auth_repository.dart';
import '../../../l10n/l10n.dart';

/// Khối "hoặc" + nút "Tiếp tục với Google", dùng chung cho màn
/// Đăng nhập và Đăng ký. Đăng nhập xong router tự chuyển về Tổng quan.
/// [onLoadingChanged] báo cho màn hình cha để khóa các nút khác khi đang chạy.
class GoogleSignInSection extends StatefulWidget {
  const GoogleSignInSection({
    super.key,
    this.enabled = true,
    this.onLoadingChanged,
  });

  final bool enabled;
  final ValueChanged<bool>? onLoadingChanged;

  @override
  State<GoogleSignInSection> createState() => _GoogleSignInSectionState();
}

class _GoogleSignInSectionState extends State<GoogleSignInSection> {
  bool _loading = false;

  void _setLoading(bool value) {
    setState(() => _loading = value);
    widget.onLoadingChanged?.call(value);
  }

  Future<void> _signIn() async {
    HapticFeedback.lightImpact();
    _setLoading(true);
    try {
      await authRepository.signInWithGoogle();
    } on AuthFailure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
    // Đăng nhập thành công thì màn này đã bị gỡ, nên kiểm tra mounted.
    if (!mounted) return;
    _setLoading(false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                t.or,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ),
            const Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: widget.enabled && !_loading ? _signIn : null,
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
          icon: _loading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.g_mobiledata_rounded, size: 28),
          label: Text(t.continueWithGoogle),
        ),
      ],
    );
  }
}
