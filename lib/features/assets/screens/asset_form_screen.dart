import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/utils/form_validators.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/asset.dart';
import '../../../data/models/asset_transaction.dart';
import '../../../data/repositories/asset_repository.dart';
import '../../../shared/widgets/edit_form_mixin.dart';
import '../../../shared/widgets/form_helpers.dart';
import '../../market/widgets/gold_value_dialog.dart';
import '../widgets/asset_type_style.dart';
import '../widgets/value_change_sheet.dart';
import '../../../l10n/l10n.dart';

/// Thêm, sửa và xóa tài sản.
/// Truyền [asset] để sửa; để null là thêm mới.
/// Sửa giá trị thì app hỏi vì sao đổi, rồi ghi giao dịch cho đúng loại.
class AssetFormScreen extends StatefulWidget {
  const AssetFormScreen({super.key, this.asset});

  final Asset? asset;

  @override
  State<AssetFormScreen> createState() => _AssetFormScreenState();
}

class _AssetFormScreenState extends State<AssetFormScreen> with EditFormMixin {
  late final TextEditingController _nameController;
  late final TextEditingController _valueController;
  late final TextEditingController _noteController;
  late AssetType _type;

  /// Loại và số chỉ vàng đang chọn.
  GoldHolding? _gold;

  /// true nếu vừa tính lại theo giá vàng trong lần mở form này.
  bool _goldPicked = false;

  @override
  void initState() {
    super.initState();
    final asset = widget.asset;
    _nameController = TextEditingController(text: asset?.name ?? '');
    _valueController = TextEditingController(
      text: asset == null ? '' : formatThousands(asset.value),
    );
    _noteController = TextEditingController(text: asset?.note ?? '');
    _type = asset?.type ?? AssetType.savings;
    _gold = asset?.gold;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _valueController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _fillFromGoldPrice() async {
    final gold = await showGoldValueDialog(context, initial: _gold);
    if (gold == null || !mounted) return;
    _valueController.text = formatThousands(gold.baseValue);
    _gold = gold;
    _goldPicked = true;
    markDirty();
  }

  Future<void> _save() async {
    if (!readyToSave()) return;
    final old = widget.asset;
    final value = parseVnd(_valueController.text) ?? 0;
    final asset = Asset(
      id: old?.id ?? '',
      name: _nameController.text.trim(),
      type: _type,
      value: value,
      updatedAt: DateTime.now(),
      note: _noteController.text.trim(),
      gold: _goldToSave(value),
    );
    if (old == null) {
      await submit(() => assetRepository.add(asset), t.assetAdded);
      return;
    }
    // Giá trị không đổi thì không có gì để hỏi.
    final reason = value == old.value
        ? ValueChangeReason.mistake
        : await askValueChangeReason(context, from: old.value, to: value);
    if (!mounted || reason == null) return;
    await submit(
      () => assetRepository.update(before: old, after: asset, reason: reason),
      t.assetUpdated,
    );
  }

  /// Số lượng vàng cần lưu cùng tài sản có giá trị [value].
  GoldHolding? _goldToSave(int value) {
    if (_type != AssetType.gold) return null;
    // Chỉ coi số chỉ khớp với giá trị khi vừa tính trong form này. Sửa mỗi
    // tên hay ghi chú thì giữ mốc cũ để vẫn biết tài sản đã nạp/rút.
    return _goldPicked ? _gold?.withBaseValue(value) : _gold;
  }

  Future<void> _delete() async {
    final asset = widget.asset!;
    final ok = await confirmDelete(context, asset.name);
    if (!mounted || !ok) return;
    await submit(() => assetRepository.delete(asset), t.assetDeleted);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEdit = widget.asset != null;

    return buildForm(
      title: isEdit ? t.editAsset : t.addAsset,
      saveLabel: isEdit ? t.saveChanges : t.addAsset,
      onSave: _save,
      deleteLabel: isEdit ? t.deleteAsset : null,
      onDelete: _delete,
      children: [
        Text(t.assetType, style: theme.textTheme.titleSmall),
        const SizedBox(height: 10),
        // Chọn loại
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final type in AssetType.values)
              ChoiceChip(
                avatar: Icon(type.icon, size: 18),
                label: Text(type.label),
                selected: _type == type,
                onSelected: (_) {
                  HapticFeedback.selectionClick();
                  _type = type;
                  markDirty();
                },
              ),
          ],
        ),
        const SizedBox(height: 24),
        TextFormField(
          controller: _nameController,
          decoration: InputDecoration(
            labelText: t.assetName,
            hintText: t.assetNameHint,
            prefixIcon: Icon(Icons.label_outline_rounded),
          ),
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          onChanged: (_) => markDirty(),
          validator: (v) => validateRequired(v, t.assetNameLower),
        ),
        const SizedBox(height: 16),
        MoneyField(
          controller: _valueController,
          label: t.currentValue,
          onChanged: markDirty,
          // Cho phép 0: tài sản đã rút hết tiền vẫn phải sửa
          // được tên, ghi chú; sổ tiết kiệm mới mở cũng có thể 0.
          validator: validateAmountOrZero,
        ),
        const SizedBox(height: 10),
        QuickAmountChips(controller: _valueController, onChanged: markDirty),
        if (_type == AssetType.gold) ...[
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerLeft,
            child: _gold == null
                ? TextButton.icon(
                    onPressed: _fillFromGoldPrice,
                    icon: const Icon(Icons.calculate_outlined),
                    label: Text(t.useGoldPrice),
                  )
                : InputChip(
                    avatar: const Icon(Icons.calculate_outlined, size: 18),
                    label: Text(_gold!.label),
                    onPressed: _fillFromGoldPrice,
                    deleteButtonTooltipMessage: t.removeGoldQuantity,
                    onDeleted: () {
                      setState(() => _gold = null);
                      markDirty();
                    },
                  ),
          ),
        ],
        const SizedBox(height: 16),
        TextFormField(
          controller: _noteController,
          decoration: InputDecoration(
            labelText: t.noteOptional,
            hintText: t.assetNoteHint,
            prefixIcon: Icon(Icons.notes_rounded),
          ),
          maxLines: 3,
          minLines: 1,
          onChanged: (_) => markDirty(),
        ),
      ],
    );
  }
}
