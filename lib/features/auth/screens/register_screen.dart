import 'package:flutter/material.dart';

import '../data/auth_repository.dart';
import '../validators.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_layout.dart';
import '../widgets/google_sign_in_button.dart';
import '../widgets/loading_button.dart';
import '../widgets/password_field.dart';

/// CN1 – Đăng ký tài khoản bằng email, hoặc tạo nhanh bằng tài khoản Google.
/// Đăng ký xong không tự chuyển màn: router `redirect` sẽ đưa về Tổng quan.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _loading = false;
  bool _googleLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading || _googleLoading) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      await authRepository.register(
        _nameController.text,
        _emailController.text,
        _passwordController.text,
      );
    } on AuthFailure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
    // Khi đăng ký thành công, router có thể đã gỡ màn này.
    if (!mounted) return;
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      showBack: true,
      children: [
        const AuthHeader(
          icon: Icons.person_add_alt_1_rounded,
          title: 'Tạo tài khoản',
          subtitle:
              'Bắt đầu theo dõi tài sản tích lũy của bạn chỉ trong '
              'một phút.',
        ),
        Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Họ tên',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.name],
                  textInputAction: TextInputAction.next,
                  validator: validateName,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.alternate_email_rounded),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.next,
                  validator: validateEmail,
                ),
                const SizedBox(height: 16),
                PasswordField(
                  controller: _passwordController,
                  label: 'Mật khẩu',
                  helperText: 'Ít nhất 6 ký tự',
                  validator: validatePassword,
                ),
                const SizedBox(height: 16),
                PasswordField(
                  controller: _confirmController,
                  label: 'Nhập lại mật khẩu',
                  validator: (value) =>
                      validateConfirmPassword(value, _passwordController.text),
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        LoadingButton(
          label: 'Tạo tài khoản',
          loading: _loading,
          onPressed: _submit,
        ),
        const SizedBox(height: 24),
        GoogleSignInSection(
          enabled: !_loading,
          onLoadingChanged: (value) => setState(() => _googleLoading = value),
        ),
      ],
    );
  }
}
