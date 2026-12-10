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
    final value = await showGoldValueDialog(context);
    if (value == null || !mounted) return;
    _valueController.text = formatThousands(value);
    _markDirty();
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final name = _nameController.text.trim();
    final value = parseVnd(_valueController.text) ?? 0;
    final note = _noteController.text.trim();
    try {
      final old = widget.asset;
      if (old == null) {
        await assetRepository.add(
          Asset(
            id: '',
            name: name,
            type: _type,
            value: value,
            updatedAt: DateTime.now(),
            note: note,
          ),
        );
      } else {
        await assetRepository.update(
          before: old,
          after: old.copyWith(name: name, type: _type, value: value, note: note),
        );
      }
      if (!mounted) return;
      _allowPop = true;
      showSaved(context, _isEdit ? 'Đã cập nhật tài sản' : 'Đã thêm tài sản');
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
      await assetRepository.delete(asset);
      if (!mounted) return;
      _allowPop = true;
      showSaved(context, 'Đã xóa tài sản và các giao dịch của nó');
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
          title: Text(_isEdit ? 'Sửa tài sản' : 'Thêm tài sản'),
          actions: [
            if (_isEdit)
              IconButton(
                tooltip: 'Xóa tài sản',
                icon: Icon(Icons.delete_outline_rounded,
                    color: theme.colorScheme.error),
                onPressed: _saving ? null : _delete,
              ),
          ],
        ),
        bottomNavigationBar: BottomSaveBar(
          label: _isEdit ? 'Lưu thay đổi' : 'Thêm tài sản',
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
                    Text('Loại tài sản', style: theme.textTheme.titleSmall),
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
                      decoration: const InputDecoration(
                        labelText: 'Tên tài sản',
                        hintText: 'Vd. Tiết kiệm Vietcombank',
                        prefixIcon: Icon(Icons.label_outline_rounded),
                      ),
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => _markDirty(),
                      validator: (v) => validateRequired(v, 'tên tài sản'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _valueController,
                      decoration: const InputDecoration(
                        labelText: 'Giá trị hiện tại',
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
                        child: TextButton.icon(
                          onPressed: _fillFromGoldPrice,
                          icon: const Icon(Icons.calculate_outlined),
                          label: const Text('Tính theo giá vàng hôm nay'),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _noteController,
                      decoration: const InputDecoration(
                        labelText: 'Ghi chú (không bắt buộc)',
                        hintText: 'Vd. lãi suất, kỳ hạn, số lượng',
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
