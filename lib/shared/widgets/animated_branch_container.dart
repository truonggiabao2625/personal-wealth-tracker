import 'package:flutter/material.dart';

/// Khung chứa các nhánh tab của `StatefulShellRoute`, giữ nguyên trạng thái
/// từng tab như `IndexedStack` nhưng có hiệu ứng chuyển mượt (trượt nhẹ theo
/// hướng tab + mờ dần) khi chuyển tab.
class AnimatedBranchContainer extends StatefulWidget {
  const AnimatedBranchContainer({
    super.key,
    required this.currentIndex,
    required this.children,
    this.duration = const Duration(milliseconds: 220),
  });

  final int currentIndex;
  final List<Widget> children;
  final Duration duration;

  @override
  State<AnimatedBranchContainer> createState() =>
      _AnimatedBranchContainerState();
}

class _AnimatedBranchContainerState extends State<AnimatedBranchContainer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late int _previousIndex;

  @override
  void initState() {
    super.initState();
    _previousIndex = widget.currentIndex;
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
      value: 1.0,
    );
  }

  @override
  void didUpdateWidget(AnimatedBranchContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.duration != oldWidget.duration) {
      _controller.duration = widget.duration;
    }
    if (widget.currentIndex != oldWidget.currentIndex) {
      _previousIndex = oldWidget.currentIndex;
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = 1.0;
      } else {
        _controller.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final direction = widget.currentIndex >= _previousIndex ? 1.0 : -1.0;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = reduceMotion
            ? 1.0
            : Curves.easeOutCubic.transform(_controller.value);
        final animating = _controller.isAnimating && !reduceMotion;

        return Stack(
          fit: StackFit.expand,
          children: [
            for (var i = 0; i < widget.children.length; i++)
              _buildBranch(
                index: i,
                isActive: i == widget.currentIndex,
                isLeaving: animating && i == _previousIndex,
                t: t,
                direction: direction,
                child: widget.children[i],
              ),
          ],
        );
      },
    );
  }

  Widget _buildBranch({
    required int index,
    required bool isActive,
    required bool isLeaving,
    required double t,
    required double direction,
    required Widget child,
  }) {
    final visible = isActive || isLeaving;
    final opacity = isActive ? t : (isLeaving ? 1.0 - t : 0.0);
    final dx = isActive
        ? direction * (1.0 - t) * 0.04
        : (isLeaving ? -direction * t * 0.04 : 0.0);

    return Offstage(
      offstage: !visible,
      child: TickerMode(
        enabled: visible,
        child: IgnorePointer(
          ignoring: !isActive,
          child: ExcludeFocus(
            excluding: !isActive,
            child: ExcludeSemantics(
              excluding: !isActive,
              child: FractionalTranslation(
                translation: Offset(dx, 0),
                child: Opacity(
                  opacity: opacity.clamp(0.0, 1.0),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
