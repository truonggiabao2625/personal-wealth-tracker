import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/utils/formatters.dart';
import '../../../data/models/market.dart';
import '../../../data/repositories/firestore_helpers.dart';
import '../../../data/repositories/market_repository.dart';

/// Hộp tính giá trị vàng theo giá hôm nay: chọn loại vàng, nhập số chỉ,
/// trả về số tiền (theo giá mua vào) để điền vào giá trị tài sản.
/// Trả null nếu người dùng đóng hộp.
Future<int?> showGoldValueDialog(BuildContext context) {
  return showDialog<int>(
    context: context,
    builder: (context) => const _GoldValueDialog(),
  );
}

class _GoldValueDialog extends StatefulWidget {
  const _GoldValueDialog();

  @override
  State<_GoldValueDialog> createState() => _GoldValueDialogState();
}

class _GoldValueDialogState extends State<_GoldValueDialog> {
  late Future<GoldBoard> _board = marketRepository.gold();
  final _chi = TextEditingController(text: '1');
  String? _code;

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
            e is DataFailure ? e.message : 'Chưa lấy được giá vàng.',
          );
        } else if (board == null) {
          content = const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        } else if (selected == null) {
          content = const Text('Nguồn giá hiện không có dữ liệu.');
        } else {
          content = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                initialValue: selected.code,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Loại vàng'),
                items: [
                  for (final g in board.items)
                    DropdownMenuItem(
                      value: g.code,
                      child: Text(g.name, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (v) => setState(() => _code = v),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _chi,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Số lượng',
                  suffixText: 'chỉ',
                  helperText: '1 lượng = 10 chỉ',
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
                'Giá mua vào ${formatVnd(selected.buy)}/lượng',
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
          title: const Text('Tính theo giá vàng hôm nay'),
          content: SingleChildScrollView(child: content),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Đóng'),
            ),
            if (snap.hasError)
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                onPressed: () =>
                    setState(() => _board = marketRepository.gold(force: true)),
                child: const Text('Thử lại'),
              )
            else
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                onPressed: value == null || value <= 0
                    ? null
                    : () => Navigator.pop(context, value),
                child: const Text('Dùng số này'),
              ),
          ],
        );
      },
    );
  }
}
