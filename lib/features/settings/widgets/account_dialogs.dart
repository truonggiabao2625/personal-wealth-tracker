import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../shared/widgets/form_helpers.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/validators.dart';

/// Mở hộp thoại đổi tên hiển thị.
Future<void> showEditNameDialog(BuildContext context, String currentName) {
  HapticFeedback.selectionClick();
  return showDialog<void>(
    context: context,
    builder: (_) => _EditNameDialog(currentName: currentName),
  );
}

/// Mở hộp thoại đổi mật khẩu (chỉ tài khoản đăng ký bằng email).
Future<void> showChangePasswordDialog(BuildContext context) {
  HapticFeedback.selectionClick();
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const _ChangePasswordDialog(),
  );
}

/// Nút Hủy và nút xác nhận có vòng quay khi đang lưu.
List<Widget> _dialogActions({
  required BuildContext context,
  required bool loading,
  required String label,
  required VoidCallback onConfirm,
}) {
  return [
    TextButton(
      onPressed: loading ? null : () => Navigator.pop(context),
      child: const Text('Hủy'),
    ),
    FilledButton(
      style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
      onPressed: loading ? null : onConfirm,
      child: loading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(label),
    ),
  ];
}

class _EditNameDialog extends StatefulWidget {
  const _EditNameDialog({required this.currentName});

  final String currentName;

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _controller = TextEditingController(text: widget.currentName);
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final name = _controller.text.trim();
    if (name == widget.currentName.trim()) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await authRepository.updateDisplayName(name);
      if (!mounted) return;
      showSaved(context, 'Đã đổi tên hiển thị');
      Navigator.pop(context);
    } on AuthFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_loading,
      child: AlertDialog(
        icon: const Icon(Icons.badge_outlined),
        title: const Text('Đổi tên hiển thị'),
        content: Form(
          key: _formKey,
          child: TextFormField(
            controller: _controller,
            enabled: !_loading,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            maxLength: 40,
            decoration: InputDecoration(
              labelText: 'Họ tên',
              prefixIcon: const Icon(Icons.person_outline_rounded),
              errorText: _error,
              errorMaxLines: 3,
            ),
            validator: validateName,
            onFieldSubmitted: (_) => _save(),
          ),
        ),
        actions: _dialogActions(
          context: context,
          loading: _loading,
          label: 'Lưu',
          onConfirm: _save,
        ),
      ),
    );
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await authRepository.changePassword(
        currentPassword: _current.text,
        newPassword: _new.text,
      );
      if (!mounted) return;
      showSaved(context, 'Đã đổi mật khẩu');
      Navigator.pop(context);
    } on AuthFailure catch (e) {
      if (!mounted) return;
      HapticFeedback.heavyImpact();
      setState(() {
        _loading = false;
        _error = e.message;
      });
    }
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      prefixIcon: const Icon(Icons.lock_outline_rounded),
      suffixIcon: IconButton(
        tooltip: _obscure ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
        icon: Icon(
          _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        ),
        onPressed: () => setState(() => _obscure = !_obscure),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      canPop: !_loading,
      child: AlertDialog(
        icon: const Icon(Icons.password_rounded),
        title: const Text('Đổi mật khẩu'),
        content: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _current,
                  enabled: !_loading,
                  obscureText: _obscure,
                  autofocus: true,
                  textInputAction: TextInputAction.next,
                  decoration: _decoration('Mật khẩu hiện tại'),
                  validator: (v) => (v == null || v.isEmpty)
                      ? 'Vui lòng nhập mật khẩu hiện tại'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _new,
                  enabled: !_loading,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.next,
                  decoration: _decoration('Mật khẩu mới'),
                  validator: (v) {
                    final error = validatePassword(v);
                    if (error != null) return error;
                    if (v == _current.text) {
                      return 'Mật khẩu mới phải khác mật khẩu hiện tại';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _confirm,
                  enabled: !_loading,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.done,
                  decoration: _decoration('Nhập lại mật khẩu mới'),
                  validator: (v) => validateConfirmPassword(v, _new.text),
                  onFieldSubmitted: (_) => _save(),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: _dialogActions(
          context: context,
          loading: _loading,
          label: 'Đổi mật khẩu',
          onConfirm: _save,
        ),
      ),
    );
  }
}
