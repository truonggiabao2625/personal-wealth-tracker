import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/projection.dart';
import '../../../shared/widgets/divided_card.dart';
import '../../../shared/widgets/form_helpers.dart';
import '../../../shared/widgets/page_list.dart';
import '../../../shared/widgets/section_header.dart';
import '../widgets/report_charts.dart';
import '../../../l10n/l10n.dart';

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

    // Gõ tới đâu tính lại tới đó.
    void refresh() => setState(() {});

    return Scaffold(
      appBar: AppBar(title: Text(t.compoundCalculator)),
      body: PageList(
        maxWidth: 600,
        children: [
          MoneyField(
            controller: _initialController,
            label: t.initialAmount,
            icon: Icons.account_balance_wallet_outlined,
            onChanged: refresh,
          ),
          const SizedBox(height: 16),
          MoneyField(
            controller: _monthlyController,
            label: t.monthlyContribution,
            icon: Icons.event_repeat_rounded,
            onChanged: refresh,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _rateController,
            decoration: InputDecoration(
              labelText: t.annualRate,
              prefixIcon: const Icon(Icons.percent_rounded),
              suffixText: t.percentPerYear,
              errorText: rate == null ? t.rateRangeError : null,
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            onChanged: (_) => refresh(),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(t.duration, style: theme.textTheme.titleSmall),
              const Spacer(),
              Text(t.yearsCount(_years), style: theme.textTheme.titleSmall),
            ],
          ),
          Slider(
            value: _years.toDouble(),
            min: 1,
            max: 40,
            divisions: 39,
            label: t.yearsCount(_years),
            onChanged: (v) {
              if (v.round() != _years) HapticFeedback.selectionClick();
              setState(() => _years = v.round());
            },
          ),
          if (rows.isNotEmpty) ...[
            const SizedBox(height: 12),
            _ResultCard(rows: rows, initial: initial),
            const SizedBox(height: 28),
            SectionHeader(title: t.byYear),
            _YearTable(rows: rows),
            const SizedBox(height: 12),
            Text(
              t.compoundNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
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
              t.afterYears(last.year),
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
                stat(t.principal, last.contributed),
                const SizedBox(width: 12),
                stat(
                  t.interest,
                  last.interest,
                  AppColors.of(context).forAmount(last.interest),
                ),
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
                  t.today,
                  style: theme.textTheme.labelSmall?.copyWith(color: muted),
                ),
                const Spacer(),
                Text(
                  t.yearN(last.year),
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

    return DividedCard(
      children: [
        for (final row in shown)
          ListTile(
            // Wrap: chữ to không đủ chỗ thì số tiền tự xuống dòng.
            title: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              children: [
                Text(t.yearN(row.year)),
                Text(formatVnd(row.balance), style: theme.textTheme.titleSmall),
              ],
            ),
            subtitle: Text(
              t.principalAndInterest(
                formatVnd(row.contributed),
                formatVnd(row.interest),
              ),
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
          ),
      ],
    );
  }
}
