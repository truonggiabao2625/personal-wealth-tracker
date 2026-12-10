import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../auth/data/auth_repository.dart';
import '../../../l10n/l10n.dart';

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
      setState(() => _error = t.pleaseEnterPassword);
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
          SnackBar(content: Text(t.accountDeleted)),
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
        title: Text(t.deleteAccountQuestion),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.deleteAccountWarning,
              ),
              const SizedBox(height: 16),
              if (!_hasPassword) ...[
                Text(
                  t.deleteAccountGoogleHint,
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
                    labelText: t.enterPasswordToConfirm,
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    errorText: _error,
                    errorMaxLines: 3,
                    suffixIcon: IconButton(
                      tooltip: _obscure ? t.showPassword : t.hidePassword,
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
            child: Text(t.cancel),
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
                : Text(t.deleteForever),
          ),
        ],
      ),
    );
  }
}
