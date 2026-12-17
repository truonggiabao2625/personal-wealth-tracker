import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/utils/formatters.dart';
import '../../../data/models/asset.dart';
import '../../../data/models/market.dart';
import '../../../data/repositories/firestore_helpers.dart';
import '../../../data/repositories/market_repository.dart';
import '../../../l10n/l10n.dart';

/// Hộp tính giá trị vàng theo giá hôm nay: chọn loại vàng, nhập số chỉ,
/// trả về loại, số chỉ và số tiền (theo giá mua vào, ở
/// [GoldHolding.baseValue]). Trả null nếu người dùng đóng hộp.
/// [initial] là loại và số chỉ điền sẵn.
Future<GoldHolding?> showGoldValueDialog(
  BuildContext context, {
  GoldHolding? initial,
}) {
  return showDialog<GoldHolding>(
    context: context,
    builder: (context) => _GoldValueDialog(initial: initial),
  );
}

class _GoldValueDialog extends StatefulWidget {
  const _GoldValueDialog({this.initial});

  final GoldHolding? initial;

  @override
  State<_GoldValueDialog> createState() => _GoldValueDialogState();
}

class _GoldValueDialogState extends State<_GoldValueDialog> {
  late Future<GoldBoard> _board = marketRepository.gold();
  late final _chi = TextEditingController(
    text: widget.initial?.chiText ?? '1',
  );
  late String? _code = widget.initial?.code;

  @override
  void dispose() {
    _chi.dispose();
    super.dispose();
  }

  double? get _chiValue {
    final v = double.tryParse(_chi.text.replaceAll(',', '.'));
    return v == null || v <= 0 ? null : v;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return FutureBuilder<GoldBoard>(
      future: _board,
      builder: (context, snap) {
        final board = snap.data;
        GoldPrice? selected;
        if (board != null && board.items.isNotEmpty) {
          selected = board.items.firstWhere(
            (g) => g.code == _code,
            orElse: () => board.items.first,
          );
        }
        final chi = _chiValue;
        final value = selected == null || chi == null
            ? null
            : selected.valueOfChi(chi);

        Widget content;
        if (snap.hasError) {
          final e = snap.error;
          content = Text(
            e is DataFailure ? e.message : t.goldPriceLoadFailed,
          );
        } else if (board == null) {
          content = const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        } else if (selected == null) {
          content = Text(t.noPriceData);
        } else {
          content = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                initialValue: selected.code,
                isExpanded: true,
                decoration: InputDecoration(labelText: t.goldType),
                items: [
                  for (final g in board.items)
                    DropdownMenuItem(
                      value: g.code,
                      child: Text(goldName(g), overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (v) => setState(() => _code = v),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _chi,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: t.quantity,
                  suffixText: t.chiUnit,
                  helperText: t.taelToChi,
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              Text(
                t.buyPricePerTael(formatVnd(selected.buy)),
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value == null ? '–' : formatVnd(value),
                  style: theme.textTheme.headlineSmall,
                ),
              ),
            ],
          );
        }

        return AlertDialog(
          icon: const Icon(Icons.diamond_outlined),
          title: Text(t.useGoldPrice),
          content: SingleChildScrollView(child: content),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t.close),
            ),
            if (snap.hasError)
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                onPressed: () =>
                    setState(() => _board = marketRepository.gold(force: true)),
                child: Text(t.retry),
              )
            else
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                onPressed:
                    selected == null ||
                        chi == null ||
                        value == null ||
                        value <= 0
                    ? null
                    : () => Navigator.pop(
                        context,
                        GoldHolding(
                          code: selected!.code,
                          chi: chi,
                          baseValue: value,
                        ),
                      ),
                child: Text(t.useThisAmount),
              ),
          ],
        );
      },
    );
  }
}
