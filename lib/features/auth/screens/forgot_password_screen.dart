import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/auth_repository.dart';
import '../validators.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_layout.dart';
import '../widgets/loading_button.dart';

/// CN3 – Quên mật khẩu: gửi thư đặt lại mật khẩu qua email.
/// Firebase bật chống dò email nên không báo lỗi khi email chưa đăng ký;
/// vì vậy màn này luôn hiện cùng một câu thông báo.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      await authRepository.sendPasswordReset(_emailController.text);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Nếu email đã đăng ký, bạn sẽ nhận được thư đặt lại mật khẩu. '
            'Kiểm tra cả mục Spam.',
          ),
        ),
      );
      context.pop();
      return;
    } on AuthFailure catch (e) {
      // Chỉ còn các lỗi như mất mạng, thử quá nhiều lần.
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      showBack: true,
      children: [
        const AuthHeader(
          icon: Icons.lock_reset_rounded,
          title: 'Quên mật khẩu?',
          subtitle: 'Nhập email bạn đã đăng ký. Chúng tôi sẽ gửi đường dẫn '
              'để bạn đặt mật khẩu mới.',
        ),
        Form(
          key: _formKey,
          child: TextFormField(
            controller: _emailController,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.alternate_email_rounded),
            ),
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(),
            validator: validateEmail,
          ),
        ),
        const SizedBox(height: 28),
        LoadingButton(
          label: 'Gửi thư đặt lại',
          loading: _loading,
          onPressed: _submit,
        ),
      ],
    );
  }
}
