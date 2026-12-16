import 'package:flutter/material.dart';

/// Logo FinVault, vẽ giống icon launcher: nền chia chéo cam/trắng và
/// mũi tên tăng trưởng đảo màu theo nền.
///
/// Tọa độ lấy từ `ic_launcher_foreground.xml`; đổi icon thì sửa cả hai nơi.
/// Màu cố định vì là màu thương hiệu, không đổi theo chế độ sáng/tối.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 64, this.radius = 8});

  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'FinVault',
      image: true,
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(radius)),
        // Viền để nửa trắng không chìm vào nền sáng.
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        child: const CustomPaint(painter: _LogoPainter()),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  static const _orange = Color(0xFFFF5A1F);
  static const _white = Color(0xFFFFFFFF);

  @override
  void paint(Canvas canvas, Size size) {
    // Icon gốc rộng 108, phần nhìn thấy là ô 72 ở giữa (bắt đầu từ 18).
    canvas
      ..scale(size.width / 72, size.height / 72)
      ..translate(-18, -18);

    const full = Rect.fromLTWH(0, 0, 108, 108);
    final lowerLeft = Path()
      ..lineTo(0, 108)
      ..lineTo(108, 108)
      ..close();
    final upperRight = Path()
      ..lineTo(108, 0)
      ..lineTo(108, 108)
      ..close();
    final arrow = Path()
      ..moveTo(31, 68)
      ..lineTo(45, 53)
      ..lineTo(55, 61)
      ..lineTo(74, 38)
      ..moveTo(63, 37)
      ..lineTo(74, 37)
      ..lineTo(74, 48);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas
      ..drawRect(full, Paint()..color = _white)
      ..drawPath(lowerLeft, Paint()..color = _orange)
      ..save()
      ..clipPath(lowerLeft)
      ..drawPath(arrow, stroke..color = _white)
      ..restore()
      ..save()
      ..clipPath(upperRight)
      ..drawPath(arrow, stroke..color = _orange)
      ..restore();
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => false;
}
