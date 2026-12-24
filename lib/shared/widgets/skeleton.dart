import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';

/// Khung chờ lúc đang tải: các khối xám có hình giống nội dung thật,
/// nhấp nháy nhẹ. Dùng thay vòng xoay để màn hình không bị trống trơn.
///
/// [hero] thêm một khối lớn ở đầu (thẻ tổng tài sản, biểu đồ...).
class SkeletonList extends StatefulWidget {
  const SkeletonList({super.key, this.hero = false, this.rows = 5});

  final bool hero;
  final int rows;

  @override
  State<SkeletonList> createState() => _SkeletonListState();
}

class _SkeletonListState extends State<SkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Người dùng tắt hiệu ứng trong cài đặt máy thì để khung đứng yên.
    if (MediaQuery.of(context).disableAnimations) {
      _pulse
        ..stop()
        ..value = 1;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: t.loading,
      child: ExcludeSemantics(
        child: FadeTransition(
          opacity: Tween(
            begin: 0.45,
            end: 1.0,
          ).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut)),
          child: ListView(
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            children: [
              if (widget.hero) ...[
                _Block(height: 150, color: colors.surfaceContainerHighest),
                const SizedBox(height: 20),
                // ListView kéo giãn con theo chiều ngang, nên cần Align để
                // giữ đúng độ rộng của dòng tiêu đề giả.
                Align(
                  alignment: Alignment.centerLeft,
                  child: _Block(
                    height: 18,
                    width: 140,
                    color: colors.surfaceContainerHighest,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              for (var i = 0; i < widget.rows; i++) ...[
                _RowSkeleton(color: colors.surfaceContainerHighest),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Một dòng giống thẻ trong danh sách: ô vuông icon và hai dòng chữ.
class _RowSkeleton extends StatelessWidget {
  const _RowSkeleton({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          _Block(height: 42, width: 42, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FractionallySizedBox(
                  widthFactor: 0.6,
                  child: _Block(height: 14, color: color),
                ),
                const SizedBox(height: 8),
                FractionallySizedBox(
                  widthFactor: 0.35,
                  child: _Block(height: 12, color: color),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _Block(height: 16, width: 70, color: color),
        ],
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.height, required this.color, this.width});

  final double height;
  final double? width;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}
