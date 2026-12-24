import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

/// Thanh tiến độ bo tròn có chuyển động mượt; đã đủ thì chuyển màu xanh.
class GoalProgressBar extends StatelessWidget {
  const GoalProgressBar({super.key, required this.progress, this.height = 8});

  final double progress;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final done = progress >= 1;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final clamped = progress.clamp(0.0, 1.0).toDouble();

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduceMotion ? clamped : 0, end: clamped),
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 550),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(height),
          child: LinearProgressIndicator(
            value: value,
            minHeight: height,
            backgroundColor: colors.surfaceContainerHighest,
            color: done ? AppColors.of(context).gain : colors.primary,
          ),
        );
      },
    );
  }
}
