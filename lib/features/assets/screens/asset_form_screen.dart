import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/form_validators.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/vnd_input_formatter.dart';
import '../../../data/models/asset.dart';
import '../../../data/repositories/asset_repository.dart';
import '../../../data/repositories/firestore_helpers.dart';
import '../../../shared/widgets/form_helpers.dart';
import '../../../shared/widgets/responsive_center.dart';
import '../../market/widgets/gold_value_dialog.dart';
import '../widgets/asset_type_style.dart';
import '../../../l10n/l10n.dart';

/// Thêm, sửa và xóa tài sản.
/// Truyền [asset] để sửa; để null là thêm mới.
/// Sửa giá trị sẽ tự ghi một giao dịch "Điều chỉnh giá" cho phần chênh lệch.
class AssetFormScreen extends StatefulWidget {
  const AssetFormScreen({super.key, this.asset});

  final Asset? asset;

  @override
  State<AssetFormScreen> createState() => _AssetFormScreenState();
}

class _AssetFormScreenState extends State<AssetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _valueController;
  late final TextEditingController _noteController;
  late AssetType _type;

  /// Loại và số chỉ vàng đang chọn.
  GoldHolding? _gold;

  /// true nếu vừa tính lại theo giá vàng trong lần mở form này.
  bool _goldPicked = false;
  bool _dirty = false;
  bool _allowPop = false;
  bool _saving = false;

  bool get _isEdit => widget.asset != null;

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

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _fillFromGoldPrice() async {
    final gold = await showGoldValueDialog(context, initial: _gold);
    if (gold == null || !mounted) return;
    _valueController.text = formatThousands(gold.baseValue);
    setState(() {
      _gold = gold;
      _goldPicked = true;
    });
    _markDirty();
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final name = _nameController.text.trim();
    final value = parseVnd(_valueController.text) ?? 0;
    final note = _noteController.text.trim();
    // Chỉ coi số chỉ khớp với giá trị khi vừa tính trong form này. Sửa mỗi
    // tên hay ghi chú thì giữ mốc cũ để vẫn biết tài sản đã nạp/rút.
    final gold = _type != AssetType.gold
        ? null
        : _goldPicked
        ? _gold?.withBaseValue(value)
        : _gold;
    try {
      final old = widget.asset;
      final bool synced;
      if (old == null) {
        synced = await assetRepository.add(
          Asset(
            id: '',
            name: name,
            type: _type,
            value: value,
            updatedAt: DateTime.now(),
            note: note,
            gold: gold,
          ),
        );
      } else {
        synced = await assetRepository.update(
          before: old,
          after: old.copyWith(
            name: name,
            type: _type,
            value: value,
            note: note,
            gold: () => gold,
          ),
        );
      }
      if (!mounted) return;
      _allowPop = true;
      showSaved(
        context,
        _isEdit ? t.assetUpdated : t.assetAdded,
        synced: synced,
      );
      context.pop();
    } on DataFailure catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showError(context, e.message);
    }
  }

  Future<void> _delete() async {
    final asset = widget.asset!;
    final ok = await confirmDelete(context, asset.name);
    if (!mounted || !ok) return;
    setState(() => _saving = true);
    try {
      final synced = await assetRepository.delete(asset);
      if (!mounted) return;
      _allowPop = true;
      showSaved(context, t.assetDeleted, synced: synced);
      context.pop();
    } on DataFailure catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showError(context, e.message);
    }
  }

  Future<void> _handleBack() async {
    final discard = await confirmDiscardChanges(context);
    if (!mounted || !discard) return;
    setState(() => _allowPop = true);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      canPop: _allowPop || !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEdit ? t.editAsset : t.addAsset),
          actions: [
            if (_isEdit)
              IconButton(
                tooltip: t.deleteAsset,
                icon: Icon(Icons.delete_outline_rounded,
                    color: theme.colorScheme.error),
                onPressed: _saving ? null : _delete,
              ),
          ],
        ),
        bottomNavigationBar: BottomSaveBar(
          label: _isEdit ? t.saveChanges : t.addAsset,
          onSave: _save,
          loading: _saving,
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ResponsiveCenter(
                maxWidth: 600,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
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
                              setState(() {
                                _type = type;
                                _dirty = true;
                              });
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
                      onChanged: (_) => _markDirty(),
                      validator: (v) => validateRequired(v, t.assetNameLower),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _valueController,
                      decoration: InputDecoration(
                        labelText: t.currentValue,
                        prefixIcon: Icon(Icons.attach_money_rounded),
                        suffixText: '₫',
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        VndInputFormatter(),
                      ],
                      onChanged: (_) => _markDirty(),
                      // Cho phép 0: tài sản đã rút hết tiền vẫn phải sửa
                      // được tên, ghi chú; sổ tiết kiệm mới mở cũng có thể 0.
                      validator: validateAmountOrZero,
                    ),
                    const SizedBox(height: 10),
                    QuickAmountChips(
                      controller: _valueController,
                      onChanged: _markDirty,
                    ),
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
                                avatar: const Icon(
                                  Icons.calculate_outlined,
                                  size: 18,
                                ),
                                label: Text(_gold!.label),
                                onPressed: _fillFromGoldPrice,
                                deleteButtonTooltipMessage:
                                    t.removeGoldQuantity,
                                onDeleted: () {
                                  setState(() => _gold = null);
                                  _markDirty();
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
                      onChanged: (_) => _markDirty(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
