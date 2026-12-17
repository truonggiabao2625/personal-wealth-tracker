import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/formatters.dart';
import '../../../data/models/market.dart';
import '../../../data/repositories/firestore_helpers.dart';
import '../../../data/repositories/market_repository.dart';
import '../../../shared/widgets/divided_card.dart';
import '../../../shared/widgets/page_list.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../l10n/l10n.dart';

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
    // Chờ cả hai để tắt vòng xoay. Lỗi thì từng thẻ tự báo nên bỏ qua ở đây.
    try {
      await Future.wait([_gold, _rates]);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Scaffold(
      appBar: AppBar(title: Text(t.goldAndRates)),
      body: PageList(
        onRefresh: _refresh,
        children: [
          SectionHeader(title: t.goldPerTael),
          FutureBuilder<GoldBoard>(
            future: _gold,
            builder: (context, snap) => _AsyncCard(
              snapshot: snap,
              onRetry: _refresh,
              builder: (board) => _GoldCard(board: board),
            ),
          ),
          const SizedBox(height: 28),
          SectionHeader(title: t.vcbRates),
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
            t.marketSourceNote,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
        ],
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
                  error is DataFailure ? error.message : t.priceLoadFailed,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              TextButton(onPressed: onRetry, child: Text(t.retry)),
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

String _time(DateTime? time) =>
    time == null ? '' : t.updatedWhen(DateFormat('HH:mm dd/MM').format(time));

/// Bảng giá vàng trong nước và thế giới.
class _GoldCard extends StatelessWidget {
  const _GoldCard({required this.board});

  final GoldBoard board;

  @override
  Widget build(BuildContext context) {
    final world = board.world;
    return DividedCard(
      children: [
        _PriceHeader(updatedAt: board.updatedAt, buyLabel: t.buyPrice),
        for (final gold in board.items)
          _PriceRow(
            name: goldName(gold),
            buy: formatThousands(gold.buy),
            sell: formatThousands(gold.sell),
          ),
        if (world != null)
          _PriceRow(
            name: t.worldGold,
            detail: 'USD/ounce',
            buy: _usd.format(world.buy),
            sell: _usd.format(world.sell),
          ),
      ],
    );
  }
}

/// Dòng đầu bảng giá: giờ cập nhật và tên hai cột.
class _PriceHeader extends StatelessWidget {
  const _PriceHeader({required this.updatedAt, required this.buyLabel});

  final DateTime? updatedAt;
  final String buyLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Expanded(child: Text(_time(updatedAt), style: style)),
          for (final label in [buyLabel, t.sellPrice])
            SizedBox(
              width: 104,
              child: Text(label, textAlign: TextAlign.end, style: style),
            ),
        ],
      ),
    );
  }
}

/// Một dòng giá: tên, dòng phụ [detail], giá mua và giá bán.
class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.name,
    required this.buy,
    required this.sell,
    this.detail,
  });

  final String name;
  final String? detail;
  final String buy;
  final String sell;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: theme.textTheme.titleSmall),
                if (detail != null)
                  Text(
                    detail!,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          _PriceCell(buy),
          _PriceCell(sell, strong: true),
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

/// Bảng tỷ giá ngoại tệ của Vietcombank.
class _RatesCard extends StatelessWidget {
  const _RatesCard({required this.board});

  final RateBoard board;

  String _format(double? rate) =>
      rate == null ? '–' : NumberFormat('#,##0.##', 'vi_VN').format(rate);

  @override
  Widget build(BuildContext context) {
    return DividedCard(
      children: [
        _PriceHeader(updatedAt: board.updatedAt, buyLabel: t.transferBuy),
        for (final rate in board.items)
          _PriceRow(
            name: rate.code,
            detail: currencyName(rate),
            buy: _format(rate.transfer),
            sell: _format(rate.sell),
          ),
      ],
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
            Text(t.currencyConverter, style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _amount,
                    decoration: InputDecoration(labelText: t.amount),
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
                    decoration: InputDecoration(labelText: t.currency),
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
              t.approximately,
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
