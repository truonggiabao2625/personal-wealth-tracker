import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../auth/data/auth_repository.dart';

/// Mở hộp thoại xóa tài khoản. Xóa xong, router tự đưa về màn Đăng nhập.
Future<void> showDeleteAccountDialog(BuildContext context) async {
  HapticFeedback.heavyImpact();
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const DeleteAccountDialog(),
  );
}

/// Xóa tài khoản (yêu cầu của Google Play): cảnh báo những gì sẽ mất,
/// bắt xác nhận lại (nhập mật khẩu, hoặc chọn lại tài khoản Google nếu
/// đăng nhập bằng Google), rồi xóa dữ liệu và tài khoản.
class DeleteAccountDialog extends StatefulWidget {
  const DeleteAccountDialog({super.key});

  @override
  State<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<DeleteAccountDialog> {
  final _passwordController = TextEditingController();

  /// false nghĩa là tài khoản Google, không có mật khẩu để nhập.
  final bool _hasPassword = authRepository.hasPassword;
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final password = _passwordController.text;
    if (_hasPassword && password.isEmpty) {
      setState(() => _error = 'Vui lòng nhập mật khẩu');
      return;
    }
    // Lấy trước khi xóa: ScaffoldMessenger nằm ở gốc app nên vẫn còn
    // sau khi router chuyển sang màn Đăng nhập.
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final deleted = await authRepository.deleteAccount(
        password: _hasPassword ? password : null,
      );
      if (deleted) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Đã xóa tài khoản và toàn bộ dữ liệu.')),
        );
      }
      if (!mounted) return;
      if (deleted) {
        // Xóa xong, router có thể đã tự chuyển sang màn Đăng nhập và gỡ
        // hộp thoại này. Chỉ tự đóng khi hộp thoại còn đang hiện trên cùng,
        // nếu không sẽ đóng nhầm màn Đăng nhập và để lại màn hình đen.
        final route = ModalRoute.of(context);
        if (route != null && route.isCurrent) Navigator.pop(context);
      } else {
        // Người dùng đóng hộp chọn tài khoản Google: chưa xóa gì cả.
        setState(() => _loading = false);
      }
    } on AuthFailure catch (e) {
      if (!mounted) return;
      HapticFeedback.heavyImpact();
      setState(() {
        _loading = false;
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return PopScope(
      canPop: !_loading,
      child: AlertDialog(
        icon: Icon(Icons.warning_amber_rounded, color: colors.error),
        title: const Text('Xóa tài khoản?'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Toàn bộ tài sản, giao dịch, mục tiêu và lịch sử tài sản '
                'của bạn sẽ bị xóa vĩnh viễn, không thể khôi phục.',
              ),
              const SizedBox(height: 16),
              if (!_hasPassword) ...[
                const Text(
                  'Bấm "Xóa vĩnh viễn" rồi chọn lại tài khoản Google của bạn '
                  'để xác nhận.',
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.error,
                    ),
                  ),
                ],
              ] else
                TextField(
                  controller: _passwordController,
                  obscureText: _obscure,
                  enabled: !_loading,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: 'Nhập mật khẩu để xác nhận',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    errorText: _error,
                    errorMaxLines: 3,
                    suffixIcon: IconButton(
                      tooltip: _obscure ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  onSubmitted: (_) => _delete(),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _loading ? null : () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
            onPressed: _loading ? null : _delete,
            child: _loading
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colors.onError,
                    ),
                  )
                : const Text('Xóa vĩnh viễn'),
          ),
        ],
      ),
    );
  }
}
