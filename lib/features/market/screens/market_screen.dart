import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/formatters.dart';
import '../../../data/models/market.dart';
import '../../../data/repositories/firestore_helpers.dart';
import '../../../data/repositories/market_repository.dart';
import '../../../shared/widgets/responsive_center.dart';
import '../../../shared/widgets/section_header.dart';

/// TV4: giá vàng trong nước, vàng thế giới, tỷ giá Vietcombank và
/// đổi nhanh ngoại tệ sang đồng.
class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  late Future<GoldBoard> _gold = marketRepository.gold();
  late Future<RateBoard> _rates = marketRepository.rates();

  Future<void> _refresh() async {
    HapticFeedback.lightImpact();
    setState(() {
      _gold = marketRepository.gold(force: true);
      _rates = marketRepository.rates(force: true);
    });
    await Future.wait<Object?>([
      _gold.then<Object?>((v) => v, onError: (_) => null),
      _rates.then<Object?>((v) => v, onError: (_) => null),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Scaffold(
      appBar: AppBar(title: const Text('Giá vàng & tỷ giá')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            ResponsiveCenter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(title: 'Giá vàng (mỗi lượng)'),
                  FutureBuilder<GoldBoard>(
                    future: _gold,
                    builder: (context, snap) => _AsyncCard(
                      snapshot: snap,
                      onRetry: _refresh,
                      builder: (board) => _GoldCard(board: board),
                    ),
                  ),
                  const SizedBox(height: 28),
                  const SectionHeader(title: 'Tỷ giá Vietcombank'),
                  FutureBuilder<RateBoard>(
                    future: _rates,
                    builder: (context, snap) => _AsyncCard(
                      snapshot: snap,
                      onRetry: _refresh,
                      builder: (board) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _ConverterCard(rates: board.items),
                          const SizedBox(height: 12),
                          _RatesCard(board: board),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Nguồn: vang.today (giá vàng), Vietcombank (tỷ giá). '
                    'Giá chỉ để tham khảo, có thể khác giá giao dịch thực tế. '
                    'Kéo xuống để cập nhật.',
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Khung chung: đang tải, lỗi (có nút thử lại) hoặc nội dung.
class _AsyncCard<T> extends StatelessWidget {
  const _AsyncCard({
    required this.snapshot,
    required this.onRetry,
    required this.builder,
  });

  final AsyncSnapshot<T> snapshot;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (snapshot.hasError) {
      final error = snapshot.error;
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                Icons.cloud_off_rounded,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  error is DataFailure
                      ? error.message
                      : 'Chưa lấy được giá. Vui lòng thử lại.',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              TextButton(onPressed: onRetry, child: const Text('Thử lại')),
            ],
          ),
        ),
      );
    }
    final data = snapshot.data;
    if (data == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    return builder(data);
  }
}

final _usd = NumberFormat('#,##0.00', 'vi_VN');

String _time(DateTime? t) =>
    t == null ? '' : 'Cập nhật ${DateFormat('HH:mm dd/MM').format(t)}';

class _GoldCard extends StatelessWidget {
  const _GoldCard({required this.board});

  final GoldBoard board;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final label = theme.textTheme.labelSmall?.copyWith(color: muted);
    final world = board.world;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(child: Text(_time(board.updatedAt), style: label)),
                SizedBox(
                  width: 104,
                  child: Text(
                    'Mua vào',
                    textAlign: TextAlign.end,
                    style: label,
                  ),
                ),
                SizedBox(
                  width: 104,
                  child: Text('Bán ra', textAlign: TextAlign.end, style: label),
                ),
              ],
            ),
          ),
          for (final g in board.items) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(g.name, style: theme.textTheme.titleSmall),
                  ),
                  _PriceCell(formatThousands(g.buy)),
                  _PriceCell(formatThousands(g.sell), strong: true),
                ],
              ),
            ),
          ],
          if (world != null) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Vàng thế giới',
                          style: theme.textTheme.titleSmall,
                        ),
                        Text('USD/ounce', style: label),
                      ],
                    ),
                  ),
                  _PriceCell(_usd.format(world.buy)),
                  _PriceCell(_usd.format(world.sell), strong: true),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PriceCell extends StatelessWidget {
  const _PriceCell(this.text, {this.strong = false});

  final String text;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(fontWeight: strong ? FontWeight.w700 : FontWeight.w500);
    return Container(
      width: 104,
      // Chừa khoảng trống bên trái để hai cột số không dính nhau khi chữ to.
      padding: const EdgeInsets.only(left: 10),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerRight,
        child: Text(text, style: style),
      ),
    );
  }
}

class _RatesCard extends StatelessWidget {
  const _RatesCard({required this.board});

  final RateBoard board;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final label = theme.textTheme.labelSmall?.copyWith(color: muted);
    String fmt(double? v) =>
        v == null ? '–' : NumberFormat('#,##0.##', 'vi_VN').format(v);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(child: Text(_time(board.updatedAt), style: label)),
                SizedBox(
                  width: 104,
                  child: Text('Mua CK', textAlign: TextAlign.end, style: label),
                ),
                SizedBox(
                  width: 104,
                  child: Text('Bán ra', textAlign: TextAlign.end, style: label),
                ),
              ],
            ),
          ),
          for (final r in board.items) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.code, style: theme.textTheme.titleSmall),
                        Text(r.name, style: label),
                      ],
                    ),
                  ),
                  _PriceCell(fmt(r.transfer)),
                  _PriceCell(fmt(r.sell), strong: true),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Đổi nhanh một số ngoại tệ sang đồng theo giá mua chuyển khoản.
class _ConverterCard extends StatefulWidget {
  const _ConverterCard({required this.rates});

  final List<ExchangeRate> rates;

  @override
  State<_ConverterCard> createState() => _ConverterCardState();
}

class _ConverterCardState extends State<_ConverterCard> {
  final _amount = TextEditingController(text: '100');
  late String _code = widget.rates.first.code;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rate = widget.rates.firstWhere(
      (r) => r.code == _code,
      orElse: () => widget.rates.first,
    );
    final amount = double.tryParse(
      _amount.text.replaceAll('.', '').replaceAll(',', '.'),
    );
    final vnd = amount == null ? null : rate.toVnd(amount);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Đổi ngoại tệ', style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _amount,
                    decoration: const InputDecoration(labelText: 'Số tiền'),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9,]')),
                    ],
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 120,
                  child: DropdownButtonFormField<String>(
                    initialValue: rate.code,
                    decoration: const InputDecoration(labelText: 'Loại'),
                    items: [
                      for (final r in widget.rates)
                        DropdownMenuItem(value: r.code, child: Text(r.code)),
                    ],
                    onChanged: (v) => setState(() => _code = v ?? _code),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Bằng khoảng',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                vnd == null ? '–' : formatVnd(vnd),
                style: theme.textTheme.headlineSmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
