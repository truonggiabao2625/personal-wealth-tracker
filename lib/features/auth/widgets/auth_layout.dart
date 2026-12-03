import 'package:flutter/material.dart';

/// Khung chung cho các màn tài khoản (CN1, CN2, CN3):
/// nền đen có quầng sáng vàng phía trên, nội dung căn giữa và cuộn được
/// khi bàn phím bật. [showBack] hiện nút quay lại trên thanh tiêu đề.
class AuthLayout extends StatelessWidget {
  const AuthLayout({super.key, required this.children, this.showBack = false});

  final List<Widget> children;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: showBack
          ? AppBar(backgroundColor: Colors.transparent)
          : null,
      body: Stack(
        children: [
          // Quầng sáng vàng mờ ở góc trên.
          Positioned(
            top: -160,
            left: -80,
            right: -80,
            child: Container(
              height: 420,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    colors.primary.withValues(alpha: 0.18),
                    colors.primary.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: reduceMotion ? 1.0 : 0.0, end: 1.0),
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                    builder: (context, t, child) {
                      return Opacity(
                        opacity: t,
                        child: Transform.translate(
                          offset: Offset(0, (1 - t) * 14),
                          child: child,
                        ),
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: children,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
