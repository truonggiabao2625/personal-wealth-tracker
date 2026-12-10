import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/utils/vnd_input_formatter.dart';
import '../../../data/models/projection.dart';
import '../../../shared/widgets/responsive_center.dart';
import '../../../shared/widgets/section_header.dart';
import '../widgets/report_charts.dart';

/// Máy tính lãi kép: nhập số tiền ban đầu, số gửi thêm mỗi tháng,
/// lãi suất năm và số năm, xem số tiền có được trong tương lai.
/// [initialAmount] điền sẵn ô số tiền ban đầu (vd. tổng tài sản hiện tại).
class CompoundCalculatorScreen extends StatefulWidget {
  const CompoundCalculatorScreen({super.key, this.initialAmount = 0});

  final int initialAmount;

  @override
  State<CompoundCalculatorScreen> createState() =>
      _CompoundCalculatorScreenState();
}

class _CompoundCalculatorScreenState extends State<CompoundCalculatorScreen> {
  late final _initialController = TextEditingController(
    text: widget.initialAmount > 0 ? formatThousands(widget.initialAmount) : '',
  );
  final _monthlyController = TextEditingController(text: '5.000.000');
  final _rateController = TextEditingController(text: '6');
  int _years = 10;

  @override
  void dispose() {
    _initialController.dispose();
    _monthlyController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  /// Lãi suất năm dạng thập phân (6 → 0.06); null nếu nhập sai.
  double? get _rate {
    final text = _rateController.text.trim().replaceAll(',', '.');
    if (text.isEmpty) return 0;
    final value = double.tryParse(text);
    if (value == null || value < 0 || value > 100) return null;
    return value / 100;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final moneyFormatters = [
      FilteringTextInputFormatter.digitsOnly,
      VndInputFormatter(),
    ];
    final rate = _rate;
    final initial = parseVnd(_initialController.text) ?? 0;
    final monthly = parseVnd(_monthlyController.text) ?? 0;
    final rows = rate == null
        ? const <ProjectionYear>[]
        : compoundProjection(
            initial: initial,
            monthly: monthly,
            annualRate: rate,
            years: _years,
          );

    void refresh(String _) => setState(() {});

    return Scaffold(
      appBar: AppBar(title: const Text('Máy tính lãi kép')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          ResponsiveCenter(
            maxWidth: 600,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _initialController,
                  decoration: const InputDecoration(
                    labelText: 'Số tiền ban đầu',
                    prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                    suffixText: '₫',
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: moneyFormatters,
                  onChanged: refresh,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _monthlyController,
                  decoration: const InputDecoration(
                    labelText: 'Gửi thêm mỗi tháng',
                    prefixIcon: Icon(Icons.event_repeat_rounded),
                    suffixText: '₫',
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: moneyFormatters,
                  onChanged: refresh,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _rateController,
                  decoration: InputDecoration(
                    labelText: 'Lãi suất mỗi năm',
                    prefixIcon: const Icon(Icons.percent_rounded),
                    suffixText: '%/năm',
                    errorText: rate == null ? 'Nhập số từ 0 đến 100' : null,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  onChanged: refresh,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text('Thời gian', style: theme.textTheme.titleSmall),
                    const Spacer(),
                    Text('$_years năm', style: theme.textTheme.titleSmall),
                  ],
                ),
                Slider(
                  value: _years.toDouble(),
                  min: 1,
                  max: 40,
                  divisions: 39,
                  label: '$_years năm',
                  onChanged: (v) {
                    if (v.round() != _years) HapticFeedback.selectionClick();
                    setState(() => _years = v.round());
                  },
                ),
                if (rows.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _ResultCard(rows: rows, initial: initial),
                  const SizedBox(height: 28),
                  const SectionHeader(title: 'Theo từng năm'),
                  _YearTable(rows: rows),
                  const SizedBox(height: 12),
                  Text(
                    'Lãi được ghép hằng tháng, tiền gửi thêm vào cuối mỗi '
                    'tháng. Kết quả chỉ để tham khảo, chưa tính thuế, phí '
                    'và lạm phát.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Số tiền cuối kỳ, tiền gốc, tiền lãi và biểu đồ tăng trưởng.
class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.rows, required this.initial});

  final List<ProjectionYear> rows;
  final int initial;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final last = rows.last;
    final muted = colors.onSurfaceVariant;

    Widget stat(String label, int value, [Color? color]) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(color: muted),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatVnd(value),
              style: theme.textTheme.titleSmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Sau ${last.year} năm bạn có',
              style: theme.textTheme.labelMedium?.copyWith(color: muted),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                formatVnd(last.balance),
                style: theme.textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                stat('Tiền gốc', last.contributed),
                const SizedBox(width: 12),
                stat('Tiền lãi', last.interest, colors.tertiary),
              ],
            ),
            const SizedBox(height: 16),
            GrowthLineChart(
              values: [initial, for (final r in rows) r.balance],
              lineColor: colors.primary,
              endColor: colors.tertiary,
              gridColor: colors.outlineVariant,
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Text(
                  'Hôm nay',
                  style: theme.textTheme.labelSmall?.copyWith(color: muted),
                ),
                const Spacer(),
                Text(
                  'Năm ${last.year}',
                  style: theme.textTheme.labelSmall?.copyWith(color: muted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Bảng số tiền cuối mỗi năm. Nhiều năm thì chỉ hiện các mốc tiêu biểu.
class _YearTable extends StatelessWidget {
  const _YearTable({required this.rows});

  final List<ProjectionYear> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final shown = rows.length <= 10
        ? rows
        : [
            for (final r in rows)
              if (r.year % 5 == 0 || r.year == 1 || r == rows.last) r,
          ];

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < shown.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            ListTile(
              title: Text('Năm ${shown[i].year}'),
              subtitle: Text(
                'Gốc ${formatVnd(shown[i].contributed)} · '
                'Lãi ${formatVnd(shown[i].interest)}',
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
              trailing: Text(
                formatVnd(shown[i].balance),
                style: theme.textTheme.titleSmall,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
