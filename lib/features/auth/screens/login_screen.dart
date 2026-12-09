import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/auth_repository.dart';
import '../validators.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_layout.dart';
import '../widgets/google_sign_in_button.dart';
import '../widgets/loading_button.dart';
import '../widgets/password_field.dart';

/// CN2 – Đăng nhập bằng email và mật khẩu, hoặc bằng tài khoản Google.
/// Đăng nhập xong không tự chuyển màn: router `redirect` sẽ đưa về Tổng quan.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  bool _googleLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading || _googleLoading) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      await authRepository.signIn(
        _emailController.text,
        _passwordController.text,
      );
    } on AuthFailure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AuthLayout(
      children: [
        Text(
          'FINVAULT',
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
            letterSpacing: 3,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 20),
        const AuthHeader(
          icon: Icons.account_balance_wallet_rounded,
          title: 'Chào mừng trở lại',
          subtitle: 'Đăng nhập để tiếp tục quản lý tài sản của bạn.',
        ),
        Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                  validator: validatePassword,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                ),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _loading || _googleLoading
                ? null
                : () => context.push('/quen-mat-khau'),
            child: const Text('Quên mật khẩu?'),
          ),
        ),
        const SizedBox(height: 12),
        LoadingButton(
          label: 'Đăng nhập',
          loading: _loading,
          onPressed: _submit,
        ),
        const SizedBox(height: 24),
        GoogleSignInSection(
          enabled: !_loading,
          onLoadingChanged: (value) => setState(() => _googleLoading = value),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Chưa có tài khoản?',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            TextButton(
              onPressed: _loading || _googleLoading
                  ? null
                  : () => context.push('/dang-ky'),
              child: const Text('Đăng ký ngay'),
            ),
          ],
        ),
      ],
    );
  }
}
