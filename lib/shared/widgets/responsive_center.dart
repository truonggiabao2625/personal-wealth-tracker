import 'package:flutter/material.dart';

/// Ngưỡng chiều rộng chuyển từ bố cục điện thoại sang màn hình lớn
/// (máy tính bảng / màn hình gập).
const double kLargeScreenBreakpoint = 600.0;

/// Giới hạn chiều rộng tối đa của nội dung trên màn hình lớn để tránh
/// thẻ và ô nhập bị kéo giãn quá mức (theo hướng dẫn adaptive layout).
class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({
    super.key,
    required this.child,
    this.maxWidth = 680.0,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
