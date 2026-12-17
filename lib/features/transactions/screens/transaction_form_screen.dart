import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/form_validators.dart';
import '../../../core/utils/vnd_input_formatter.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/asset.dart';
import '../../../data/models/asset_transaction.dart';
import '../../../data/repositories/asset_repository.dart';
import '../../../data/repositories/firestore_helpers.dart';
import '../../../data/repositories/transaction_repository.dart';
import '../../../shared/widgets/form_helpers.dart';
import '../../../shared/widgets/responsive_center.dart';
import '../../../l10n/l10n.dart';

/// TV2: thêm, sửa hoặc xóa giao dịch nạp/rút của một tài sản.
/// Lưu xong, giá trị tài sản được cộng (nạp) hoặc trừ (rút) tương ứng;
/// sửa/xóa thì giá trị tài sản được bù lại cho khớp.
class TransactionFormScreen extends StatefulWidget {
  const TransactionFormScreen({
    super.key,
    this.item,
    this.initialAssetId,
    this.initialType,
  });

  /// Giao dịch cần sửa; null là thêm mới.
  final AssetTransaction? item;

  /// Khi thêm mới: tài sản và loại giao dịch chọn sẵn
  /// (vd. bấm "Rút ra" trong màn chi tiết tài sản).
  final String? initialAssetId;
  final TransactionType? initialType;

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  TransactionType _type = TransactionType.deposit;
  String? _assetId;
  DateTime _date = DateTime.now();
  bool _dirty = false;
  bool _allowPop = false;
  bool _saving = false;

  /// null nghĩa là đang tải danh sách tài sản.
  List<Asset>? _assets;
  late final StreamSubscription<List<Asset>> _assetsSub;

  bool get _isEdit => widget.item != null;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    if (item != null) {
      _type = item.type;
      _assetId = item.assetId;
      _amountController.text = formatThousands(item.amount);
      _date = item.date;
      _noteController.text = item.note;
    } else {
      _assetId = widget.initialAssetId;
      _type = widget.initialType ?? TransactionType.deposit;
    }
    _assetsSub = assetRepository.watchAll().listen(
      (assets) => setState(() => _assets = assets),
      onError: (_) => setState(() => _assets = const []),
    );
  }

  Asset? get _selectedAsset {
    for (final asset in _assets ?? const <Asset>[]) {
      if (asset.id == _assetId) return asset;
    }
    return null;
  }

  @override
  void dispose() {
    _assetsSub.cancel();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await pickDate(
      context,
      initial: _date,
      first: DateTime(now.year - 5),
      last: now,
    );
    if (!mounted || picked == null) return;
    setState(() {
      // Giữ giờ hiện tại để giao dịch trong cùng ngày vẫn đúng thứ tự.
      _date = DateTime(
        picked.year,
        picked.month,
        picked.day,
        now.hour,
        now.minute,
      );
      _dirty = true;
    });
  }

  /// Giao dịch đang nhập trên form.
  AssetTransaction _draft(Asset asset) {
    return AssetTransaction(
      id: widget.item?.id ?? '',
      assetId: asset.id,
      assetName: asset.name,
      type: _type,
      amount: parseVnd(_amountController.text) ?? 0,
      date: _date,
      note: _noteController.text.trim(),
    );
  }

  /// Số tiền hợp lệ, và sau khi lưu giá trị tài sản không được âm.
  String? _validateAmount(String? value) {
    final error = validateAmount(value);
    if (error != null) return error;
    final asset = _selectedAsset;
    if (asset == null) return null;
    // Giá trị tài sản nếu không có giao dịch đang sửa.
    final base = assetValueAfter(asset.value, before: widget.item);
    final amount = parseVnd(value ?? '') ?? 0;
    if (_type == TransactionType.withdraw && amount > base) {
      return base > 0
          ? t.maxWithdraw(formatVnd(base))
          : t.nothingToWithdraw;
    }
    if (_type == TransactionType.deposit && base + amount < 0) {
      return t.minDeposit(formatVnd(-base));
    }
    return null;
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final asset = _selectedAsset;
    if (asset == null) return;
    setState(() => _saving = true);
    try {
      final before = widget.item;
      final bool synced;
      if (before == null) {
        synced = await transactionRepository.add(_draft(asset));
      } else {
        synced = await transactionRepository.update(
          before: before,
          after: _draft(asset),
        );
      }
      if (!mounted) return;
      _allowPop = true;
      showSaved(
        context,
        _isEdit ? t.transactionUpdated : t.transactionAdded,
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
    final item = widget.item!;
    final asset = _selectedAsset;
    // Xóa một lần nạp mà tiền đó đã bị rút ra sau này thì tài sản sẽ âm.
    if (asset != null && assetValueAfter(asset.value, before: item) < 0) {
      showError(
        context,
        t.cantDeleteWithdrawn,
      );
      return;
    }
    final ok = await confirmDelete(
      context,
      '${item.type.label} ${formatVnd(item.amount)}',
    );
    if (!mounted || !ok) return;
    setState(() => _saving = true);
    try {
      final synced = await transactionRepository.delete(item);
      if (!mounted) return;
      _allowPop = true;
      showSaved(context, t.transactionDeleted, synced: synced);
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
    return PopScope(
      canPop: _allowPop || !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEdit ? t.editTransaction : t.addTransaction),
          actions: [
            if (_isEdit)
              IconButton(
                tooltip: t.deleteTransaction,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: Theme.of(context).colorScheme.error,
                ),
                onPressed: _saving || _assets == null ? null : _delete,
              ),
          ],
        ),
        bottomNavigationBar: BottomSaveBar(
          label: t.saveTransaction,
          onSave: _save,
          loading: _saving,
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.all(16),
            children: [
              ResponsiveCenter(
                maxWidth: 600,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SegmentedButton<TransactionType>(
                      segments: [
                        ButtonSegment(
                          value: TransactionType.deposit,
                          icon: Icon(Icons.south_west_rounded),
                          label: Text(t.txDeposit),
                        ),
                        ButtonSegment(
                          value: TransactionType.withdraw,
                          icon: Icon(Icons.north_east_rounded),
                          label: Text(t.txWithdraw),
                        ),
                      ],
                      selected: {_type},
                      onSelectionChanged: (s) {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _type = s.first;
                          _dirty = true;
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      initialValue: _assetId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: t.csvAsset,
                        prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                      ),
                      hint: Text(
                        _assets == null
                            ? t.loadingAssets
                            : _assets!.isEmpty
                            ? t.noAssetsAddFirst
                            : t.chooseAsset,
                      ),
                      // Dropdown bị khóa thì Flutter hiện disabledHint thay
                      // cho mục đang chọn.
                      disabledHint: Text(
                        _selectedAsset == null
                            ? widget.item?.assetName ?? ''
                            : '${_selectedAsset!.name} · '
                                  '${formatVnd(_selectedAsset!.value)}',
                        overflow: TextOverflow.ellipsis,
                      ),
                      items: [
                        for (final asset in _assets ?? const <Asset>[])
                          DropdownMenuItem(
                            value: asset.id,
                            child: Text(
                              '${asset.name} · ${formatVnd(asset.value)}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      // Khi sửa thì không đổi tài sản: muốn chuyển sang tài
                      // sản khác thì xóa giao dịch này rồi thêm mới.
                      onChanged: _isEdit
                          ? null
                          : (v) {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _assetId = v;
                                _dirty = true;
                              });
                            },
                      validator: (v) =>
                          v == null ? t.pleaseChooseAsset : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _amountController,
                      decoration: InputDecoration(
                        labelText: t.amount,
                        prefixIcon: Icon(Icons.attach_money_rounded),
                        suffixText: '₫',
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        VndInputFormatter(),
                      ],
                      onChanged: (_) => _markDirty(),
                      validator: _validateAmount,
                    ),
                    const SizedBox(height: 10),
                    QuickAmountChips(
                      controller: _amountController,
                      onChanged: _markDirty,
                    ),
                    const SizedBox(height: 16),
                    DateField(
                      label: t.transactionDate,
                      value: _date,
                      onTap: _pickDate,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _noteController,
                      decoration: InputDecoration(
                        labelText: t.noteOptional,
                        prefixIcon: Icon(Icons.notes_rounded),
                      ),
                      maxLines: 2,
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
