import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/l10n.dart';

/// Thẻ tổng tài sản: tổng tiền, đang lãi hay lỗ bao nhiêu, xu hướng 30 ngày
/// và tiền vào/ra tháng này. Có nút ẩn/hiện số tiền.
class NetWorthCard extends StatefulWidget {
  const NetWorthCard({
    super.key,
    required this.total,
    required this.trend,
    required this.profit,
    required this.profitRate,
    required this.monthFlow,
  });

  final int total;

  /// Tổng tài sản mỗi ngày trong 30 ngày qua, cũ nhất trước.
  final List<int> trend;

  /// Tổng lãi/lỗ của mọi tài sản và tỷ lệ so với tiền gốc.
  final int profit;
  final double? profitRate;

  /// Tiền nạp trừ tiền rút trong tháng này.
  final int monthFlow;

  @override
  State<NetWorthCard> createState() => _NetWorthCardState();
}

class _NetWorthCardState extends State<NetWorthCard> {
  bool _hidden = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final onCard = colors.onPrimary;
    // Thẻ có nền ngược với màn hình (đen khi giao diện sáng), nên màu
    // lãi/lỗ cũng lấy từ bộ màu ngược lại.
    final cardColors = theme.brightness == Brightness.light
        ? AppColors.dark
        : AppColors.light;
    final showTrend = widget.trend.toSet().length > 1;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final amountStyle = theme.textTheme.headlineLarge?.copyWith(
      color: onCard,
      fontWeight: FontWeight.w800,
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 12, 20),
      decoration: BoxDecoration(
        // Khối đen phẳng, bóng cam đổ cứng.
        color: colors.primary,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(color: colors.tertiary, offset: const Offset(6, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  t.netWorth,
                  style: theme.textTheme.titleSmall?.copyWith(color: onCard),
                ),
              ),
              IconButton(
                tooltip: _hidden ? t.showAmounts : t.hideAmounts,
                color: onCard,
                onPressed: () {
                  HapticFeedback.lightImpact();
                  setState(() => _hidden = !_hidden);
                },
                icon: Icon(
                  _hidden
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
            ],
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Align(
              key: ValueKey(_hidden),
              alignment: Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: _hidden
                    ? Text('••••••••• ₫', style: amountStyle)
                    : TweenAnimationBuilder<double>(
                        // Lần đầu đếm từ 0 lên; khi số đổi thì chạy từ số cũ
                        // sang số mới.
                        tween: Tween(end: widget.total.toDouble()),
                        duration: reduceMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 900),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) => Text(
                          formatVnd(value.round()),
                          semanticsLabel: formatVnd(widget.total),
                          style: amountStyle,
                        ),
                      ),
              ),
            ),
          ),
          if (!_hidden && widget.profit != 0) ...[
            const SizedBox(height: 4),
            _buildProfit(cardColors.forAmount(widget.profit)),
          ],
          // Số không đổi suốt 30 ngày thì biểu đồ chỉ là đường ngang: ẩn đi.
          if (!_hidden && showTrend) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _Sparkline(
                values: widget.trend,
                color: colors.tertiary,
                reduceMotion: reduceMotion,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Divider(color: onCard.withValues(alpha: 0.18), endIndent: 8),
          const SizedBox(height: 12),
          Text(
            _flowText(),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: onCard.withValues(alpha: 0.72),
            ),
          ),
        ],
      ),
    );
  }

  /// Vd. "+2.000.000 ₫ tháng này".
  String _flowText() {
    if (_hidden) return t.flowThisMonth('•••');
    if (widget.monthFlow == 0) return t.noFlowThisMonth;
    return t.flowThisMonth(formatSignedVnd(widget.monthFlow));
  }

  /// Dòng "Lãi +1.000.000 ₫ (+6,7%)".
  Widget _buildProfit(Color color) {
    final amount = formatProfit(widget.profit, widget.profitRate);
    return Row(
      children: [
        Icon(trendIcon(widget.profit), size: 20, color: color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            widget.profit < 0 ? t.lossLine(amount) : t.profitLine(amount),
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

/// Biểu đồ đường nhỏ, không trục, chỉ để thấy xu hướng 30 ngày.
class _Sparkline extends StatelessWidget {
  const _Sparkline({
    required this.values,
    required this.color,
    required this.reduceMotion,
  });

  final List<int> values;
  final Color color;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final change = values.last - values.first;
    return Semantics(
      label: change == 0
          ? t.trendFlat
          : change > 0
          ? t.trendUp(formatVnd(change.abs()))
          : t.trendDown(formatVnd(change.abs())),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: reduceMotion ? 1 : 0, end: 1),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, progress, _) => SizedBox(
          height: 40,
          width: double.infinity,
          child: CustomPaint(
            painter: _SparklinePainter(values, color, progress),
          ),
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter(this.values, this.color, this.progress);

  final List<int> values;
  final Color color;

  /// 0..1: phần đường đã vẽ, để đường chạy dần từ trái sang phải.
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final lo = values.reduce(math.min).toDouble();
    final hi = values.reduce(math.max).toDouble();
    final span = hi - lo;
    Offset at(int i) {
      final x = size.width * i / (values.length - 1);
      // Không đổi thì vẽ đường ngang ở giữa.
      final y = span == 0
          ? size.height / 2
          : size.height - (values[i] - lo) / span * (size.height - 4) - 2;
      return Offset(x, y);
    }

    final line = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      line.lineTo(at(i).dx, at(i).dy);
    }
    final area = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width * progress, size.height));
    canvas.drawPath(area, Paint()..color = color.withValues(alpha: 0.22));
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SparklinePainter old) =>
      old.progress != progress || old.color != color || old.values != values;
}
