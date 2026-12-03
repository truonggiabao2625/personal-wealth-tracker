import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../auth/data/auth_repository.dart';

/// Mở hộp thoại xóa tài khoản. Xóa xong, router tự đưa về màn Đăng nhập.
Future<void> showDeleteAccountDialog(BuildContext context) async {
  HapticFeedback.heavyImpact();
  final messenger = ScaffoldMessenger.of(context);
  final deleted = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const DeleteAccountDialog(),
  );
  if (deleted == true) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Đã xóa tài khoản và toàn bộ dữ liệu.')),
    );
  }
}

/// Xóa tài khoản (yêu cầu của Google Play): cảnh báo những gì sẽ mất,
/// bắt nhập lại mật khẩu, rồi xóa dữ liệu và tài khoản.
class DeleteAccountDialog extends StatefulWidget {
  const DeleteAccountDialog({super.key});

  @override
  State<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<DeleteAccountDialog> {
  final _passwordController = TextEditingController();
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
    if (password.isEmpty) {
      setState(() => _error = 'Vui lòng nhập mật khẩu');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await authRepository.deleteAccount(password);
      if (!mounted) return;
      Navigator.pop(context, true);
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
