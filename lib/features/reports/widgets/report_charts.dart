import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Biểu đồ đường tổng tài sản theo ngày (vẽ tay, không cần thư viện).
/// [values] theo thứ tự thời gian, cần ít nhất 2 điểm.
class GrowthLineChart extends StatelessWidget {
  const GrowthLineChart({
    super.key,
    required this.values,
    required this.lineColor,
    required this.endColor,
    required this.gridColor,
  });

  final List<int> values;
  final Color lineColor;
  final Color endColor;
  final Color gridColor;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(double.infinity, 160),
      painter: _LinePainter(
        values: values,
        lineColor: lineColor,
        endColor: endColor,
        gridColor: gridColor,
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  const _LinePainter({
    required this.values,
    required this.lineColor,
    required this.endColor,
    required this.gridColor,
  });

  final List<int> values;
  final Color lineColor;
  final Color endColor;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    const pad = 8.0;
    final h = size.height - pad * 2;
    final w = size.width - pad * 2;

    var minV = values.reduce(math.min).toDouble();
    var maxV = values.reduce(math.max).toDouble();
    if (maxV == minV) {
      // Đường phẳng: nới khoảng để vẽ giữa biểu đồ.
      maxV += 1;
      minV -= 1;
    }

    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = pad + h * i / 3;
      canvas.drawLine(Offset(pad, y), Offset(size.width - pad, y), grid);
    }

    Offset point(int i) => Offset(
      pad + w * i / (values.length - 1),
      pad + h * (1 - (values[i] - minV) / (maxV - minV)),
    );

    final line = Path()..moveTo(point(0).dx, point(0).dy);
    for (var i = 1; i < values.length; i++) {
      final p = point(i);
      line.lineTo(p.dx, p.dy);
    }

    final area = Path.from(line)
      ..lineTo(point(values.length - 1).dx, size.height - pad)
      ..lineTo(point(0).dx, size.height - pad)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            endColor.withValues(alpha: 0.22),
            endColor.withValues(alpha: 0),
          ],
        ).createShader(Offset.zero & size),
    );

    canvas.drawPath(
      line,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    final end = point(values.length - 1);
    canvas.drawCircle(end, 6, Paint()..color = endColor);
    canvas.drawCircle(end, 2.5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.values != values ||
      old.lineColor != lineColor ||
      old.endColor != endColor ||
      old.gridColor != gridColor;
}

/// Một cột đôi trong biểu đồ tháng: tiền vào và tiền ra.
class MonthBar {
  const MonthBar({
    required this.label,
    required this.inflow,
    required this.outflow,
  });

  final String label;
  final int inflow;
  final int outflow;
}

/// Biểu đồ cột đôi tiền vào/tiền ra theo tháng.
class MonthlyBarChart extends StatelessWidget {
  const MonthlyBarChart({
    super.key,
    required this.bars,
    required this.inColor,
    required this.outColor,
    required this.labelStyle,
    required this.gridColor,
  });

  final List<MonthBar> bars;
  final Color inColor;
  final Color outColor;
  final TextStyle labelStyle;
  final Color gridColor;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(double.infinity, 170),
      painter: _BarPainter(
        bars: bars,
        inColor: inColor,
        outColor: outColor,
        labelStyle: labelStyle,
        gridColor: gridColor,
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  const _BarPainter({
    required this.bars,
    required this.inColor,
    required this.outColor,
    required this.labelStyle,
    required this.gridColor,
  });

  final List<MonthBar> bars;
  final Color inColor;
  final Color outColor;
  final TextStyle labelStyle;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (bars.isEmpty) return;
    const labelHeight = 22.0;
    final chartHeight = size.height - labelHeight;
    var maxV = 0;
    for (final b in bars) {
      maxV = math.max(maxV, math.max(b.inflow, b.outflow));
    }

    canvas.drawLine(
      Offset(0, chartHeight),
      Offset(size.width, chartHeight),
      Paint()
        ..color = gridColor
        ..strokeWidth = 1,
    );

    final slot = size.width / bars.length;
    final barWidth = math.min(14.0, slot / 3.2);
    for (var i = 0; i < bars.length; i++) {
      final center = slot * i + slot / 2;
      void bar(int value, double left, Color color) {
        if (maxV == 0 || value == 0) return;
        final height = math.max(2.0, (chartHeight - 4) * value / maxV);
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTWH(left, chartHeight - height, barWidth, height),
            topLeft: const Radius.circular(2),
            topRight: const Radius.circular(2),
          ),
          Paint()..color = color,
        );
      }

      bar(bars[i].inflow, center - barWidth - 1.5, inColor);
      bar(bars[i].outflow, center + 1.5, outColor);

      final text = TextPainter(
        text: TextSpan(text: bars[i].label, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: slot);
      text.paint(canvas, Offset(center - text.width / 2, chartHeight + 6));
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.bars != bars ||
      old.inColor != inColor ||
      old.outColor != outColor ||
      old.gridColor != gridColor;
}
