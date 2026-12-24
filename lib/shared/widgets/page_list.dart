import 'package:flutter/material.dart';

import 'responsive_center.dart';

/// Thân của hầu hết các màn hình: danh sách cuộn dọc, nội dung kéo hết chiều
/// ngang nhưng không rộng quá [maxWidth] trên máy tính bảng.
/// Có [onRefresh] thì kéo xuống được để làm mới.
class PageList extends StatelessWidget {
  const PageList({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 28),
    this.maxWidth = 680,
    this.onRefresh,
  });

  final List<Widget> children;
  final EdgeInsets padding;
  final double maxWidth;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final list = ListView(
      // Luôn cuộn được, kể cả khi nội dung ngắn, để kéo làm mới được.
      physics: onRefresh == null ? null : const AlwaysScrollableScrollPhysics(),
      padding: padding,
      children: [
        ResponsiveCenter(
          maxWidth: maxWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ],
    );
    if (onRefresh == null) return list;
    return RefreshIndicator(onRefresh: onRefresh!, child: list);
  }
}
