import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/asset.dart';
import '../../../data/models/market.dart';
import '../../../data/repositories/asset_repository.dart';
import '../../../data/repositories/firestore_helpers.dart';
import '../../../data/repositories/market_repository.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/form_helpers.dart';
import '../../market/widgets/gold_value_dialog.dart';

/// Thẻ giá vàng trong màn chi tiết tài sản loại vàng: tính giá trị theo giá
/// hôm nay từ số chỉ đã lưu, bấm một nút để cập nhật.
///
/// Phần chênh lệch được ghi thành giao dịch "Điều chỉnh giá" nên lãi/lỗ vẫn
/// đúng. Nếu tài sản đã nạp/rút sau lần tính trước thì số chỉ có thể không
/// còn đúng, nên thẻ yêu cầu nhập lại thay vì ghi đè giá trị.
class GoldPriceCard extends StatefulWidget {
  const GoldPriceCard({
    super.key,
    required this.asset,
    this.loadBoard,
    this.onSave,
  });

  final Asset asset;

  /// Thay nguồn giá và lệnh lưu khi viết test.
  final Future<GoldBoard> Function({bool force})? loadBoard;
  final Future<bool> Function(GoldHolding gold)? onSave;

  @override
  State<GoldPriceCard> createState() => _GoldPriceCardState();
}

class _GoldPriceCardState extends State<GoldPriceCard> {
  late Future<GoldBoard> _board = _load();
  bool _saving = false;

  Future<GoldBoard> _load({bool force = false}) =>
      (widget.loadBoard ?? marketRepository.gold)(force: force);

  Future<bool> _write(GoldHolding gold) {
    final asset = widget.asset;
    return assetRepository.update(
      before: asset,
      after: asset.copyWith(value: gold.baseValue, gold: () => gold),
    );
  }

  Future<void> _save(GoldHolding gold) async {
    if (_saving) return;
    HapticFeedback.lightImpact();
    setState(() => _saving = true);
    try {
      final synced = await (widget.onSave ?? _write)(gold);
      if (mounted) showSaved(context, t.goldUpdated, synced: synced);
    } on DataFailure catch (e) {
      if (mounted) showError(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _enterQuantity() async {
    final gold = await showGoldValueDialog(context, initial: widget.asset.gold);
    if (gold != null && mounted) await _save(gold);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gold = widget.asset.gold;
    final small = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    final List<Widget> children;
    if (gold == null) {
      children = [
        Text(t.goldNoQuantity, style: theme.textTheme.bodyMedium),
        _button(t.enterGoldQuantity, _enterQuantity),
      ];
    } else if (gold.baseValue != widget.asset.value) {
      children = [
        Text(gold.label, style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(t.goldQuantityOutdated, style: theme.textTheme.bodyMedium),
        _button(t.reenterGoldQuantity, _enterQuantity),
      ];
    } else {
      children = [
        Text(gold.label, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        FutureBuilder<GoldBoard>(
          future: _board,
          builder: (context, snap) => _price(context, gold, snap, small),
        ),
      ];
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }

  Widget _price(
    BuildContext context,
    GoldHolding gold,
    AsyncSnapshot<GoldBoard> snap,
    TextStyle? small,
  ) {
    if (snap.connectionState != ConnectionState.done) {
      return const LinearProgressIndicator();
    }
    final board = snap.data;
    if (board == null) {
      final e = snap.error;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(e is DataFailure ? e.message : t.goldPriceLoadFailed),
          _button(t.retry, () {
            setState(() {
              _board = _load(force: true);
            });
          }),
        ],
      );
    }
    final price = board.priceOf(gold.code);
    if (price == null) return Text(t.goldTypeNoPrice);

    final theme = Theme.of(context);
    final appColors = AppColors.of(context);
    final value = price.valueOfChi(gold.chi);
    final diff = value - widget.asset.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.goldTodayValue, style: small),
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(formatVnd(value), style: theme.textTheme.titleLarge),
            if (diff != 0)
              Text(
                formatSignedVnd(diff),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: diff < 0 ? appColors.loss : appColors.gain,
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(t.buyPricePerTael(formatVnd(price.buy)), style: small),
        if (diff == 0) ...[
          const SizedBox(height: 8),
          Text(t.goldUpToDate, style: theme.textTheme.bodyMedium),
        ] else
          _button(t.updateToTodayPrice, () => _save(gold.withBaseValue(value))),
      ],
    );
  }

  Widget _button(String label, VoidCallback onPressed) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: OutlinedButton(
      onPressed: _saving ? null : onPressed,
      child: Text(label, textAlign: TextAlign.center),
    ),
  );
}
