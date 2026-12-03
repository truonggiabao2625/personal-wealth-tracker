import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/form_validators.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/vnd_input_formatter.dart';
import '../../../data/models/asset.dart';
import '../../../shared/widgets/form_helpers.dart';
import '../../../shared/widgets/responsive_center.dart';
import '../widgets/asset_type_style.dart';

/// CN7 – Thêm tài sản, CN8 – Sửa tài sản, CN9 – Xóa tài sản.
/// Truyền [asset] để sửa; để null là thêm mới.
/// Hiện chỉ dựng giao diện, bấm Lưu/Xóa chưa ghi dữ liệu thật.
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

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    _allowPop = true;
    showSampleSaved(
      context,
      _isEdit ? 'Đã cập nhật tài sản' : 'Đã thêm tài sản',
    );
    context.pop();
  }

  Future<void> _delete() async {
    final ok = await confirmDelete(context, widget.asset!.name);
    if (!mounted || !ok) return;
    _allowPop = true;
    showSampleSaved(context, 'Đã xóa tài sản');
    context.pop();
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
                onPressed: _delete,
              ),
          ],
        ),
        bottomNavigationBar: BottomSaveBar(
          label: _isEdit ? 'Lưu thay đổi' : 'Thêm tài sản',
          onSave: _save,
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
                    // CN13 – Chọn loại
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
                      validator: validateAmount,
                    ),
                    const SizedBox(height: 10),
                    QuickAmountChips(
                      controller: _valueController,
                      onChanged: _markDirty,
                    ),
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
