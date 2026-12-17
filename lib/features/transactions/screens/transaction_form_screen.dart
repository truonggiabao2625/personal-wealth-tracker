import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/form_validators.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/asset.dart';
import '../../../data/models/asset_transaction.dart';
import '../../../data/repositories/asset_repository.dart';
import '../../../data/repositories/transaction_repository.dart';
import '../../../shared/widgets/edit_form_mixin.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/form_helpers.dart';
import '../../../shared/widgets/live_data_mixin.dart';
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
    this.assets,
  });

  /// Giao dịch cần sửa; null là thêm mới.
  final AssetTransaction? item;

  /// Khi thêm mới: tài sản và loại giao dịch chọn sẵn
  /// (vd. bấm "Rút ra" trong màn chi tiết tài sản).
  final String? initialAssetId;
  final TransactionType? initialType;

  /// Để test truyền dữ liệu giả; mặc định đọc từ Firestore.
  final Stream<List<Asset>>? assets;

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen>
    with LiveDataMixin, EditFormMixin {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  TransactionType _type = TransactionType.deposit;
  String? _assetId;
  DateTime _date = DateTime.now();

  /// null nghĩa là đang tải danh sách tài sản.
  List<Asset>? _assets;

  @override
  void listenToData() {
    listen(
      widget.assets ?? assetRepository.watchAll(),
      (data) => _assets = data,
    );
  }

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
  }

  Asset? get _selectedAsset {
    for (final asset in _assets ?? const <Asset>[]) {
      if (asset.id == _assetId) return asset;
    }
    return null;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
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
    // Giữ giờ hiện tại để giao dịch trong cùng ngày vẫn đúng thứ tự.
    _date = DateTime(
      picked.year,
      picked.month,
      picked.day,
      now.hour,
      now.minute,
    );
    markDirty();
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
      return base > 0 ? t.maxWithdraw(formatVnd(base)) : t.nothingToWithdraw;
    }
    if (_type == TransactionType.deposit && base + amount < 0) {
      return t.minDeposit(formatVnd(-base));
    }
    return null;
  }

  Future<void> _save() async {
    if (!readyToSave()) return;
    final asset = _selectedAsset;
    if (asset == null) return;
    final before = widget.item;
    final after = _draft(asset);
    if (before == null) {
      await submit(() => transactionRepository.add(after), t.transactionAdded);
    } else {
      await submit(
        () => transactionRepository.update(before: before, after: after),
        t.transactionUpdated,
      );
    }
  }

  Future<void> _delete() async {
    final item = widget.item!;
    final asset = _selectedAsset;
    // Xóa một lần nạp mà tiền đó đã bị rút ra sau này thì tài sản sẽ âm.
    if (asset != null && assetValueAfter(asset.value, before: item) < 0) {
      showError(context, t.cantDeleteWithdrawn);
      return;
    }
    final ok = await confirmDelete(
      context,
      '${item.type.label} ${formatVnd(item.amount)}',
    );
    if (!mounted || !ok) return;
    await submit(
      () => transactionRepository.delete(item),
      t.transactionDeleted,
    );
  }

  /// Chưa có tài sản nào thì không có chỗ để nạp/rút: mời thêm tài sản
  /// trước. Thêm xong quay lại, form tự hiện ra.
  Widget _buildNoAssets() {
    return Center(
      child: SingleChildScrollView(
        child: EmptyState(
          icon: Icons.account_balance_wallet_outlined,
          title: t.noAssetsYet,
          message: t.noAssetsAddFirst,
          actionLabel: t.addAsset,
          onAction: () => context.push('/tai-san/them'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = _isEdit ? t.editTransaction : t.addTransaction;
    final assets = _assets;
    if (loadFailed || assets == null || assets.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: loadFailed || assets == null
            ? loadingOrError()
            : _buildNoAssets(),
      );
    }

    return buildForm(
      title: title,
      saveLabel: t.saveTransaction,
      onSave: _save,
      deleteLabel: _isEdit ? t.deleteTransaction : null,
      onDelete: _delete,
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
            _type = s.first;
            markDirty();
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
          hint: Text(t.chooseAsset),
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
            for (final asset in assets)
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
                  _assetId = v;
                  markDirty();
                },
          validator: (v) => v == null ? t.pleaseChooseAsset : null,
        ),
        const SizedBox(height: 16),
        MoneyField(
          controller: _amountController,
          label: t.amount,
          onChanged: markDirty,
          validator: _validateAmount,
        ),
        const SizedBox(height: 10),
        QuickAmountChips(controller: _amountController, onChanged: markDirty),
        const SizedBox(height: 16),
        DateField(label: t.transactionDate, value: _date, onTap: _pickDate),
        const SizedBox(height: 16),
        TextFormField(
          controller: _noteController,
          decoration: InputDecoration(
            labelText: t.noteOptional,
            prefixIcon: Icon(Icons.notes_rounded),
          ),
          maxLines: 2,
          onChanged: (_) => markDirty(),
        ),
      ],
    );
  }
}
