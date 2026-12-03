import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/form_validators.dart';
import '../../../core/utils/vnd_input_formatter.dart';
import '../../../data/mock_data.dart';
import '../../../data/models/asset_transaction.dart';
import '../../../shared/widgets/form_helpers.dart';
import '../../../shared/widgets/responsive_center.dart';

/// TV2: thêm giao dịch nạp/rút cho một tài sản (ghi số CN theo đề).
/// Hiện chỉ dựng giao diện, bấm Lưu chưa ghi dữ liệu thật.
class TransactionFormScreen extends StatefulWidget {
  const TransactionFormScreen({super.key});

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

  @override
  void dispose() {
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
      _date = picked;
      _dirty = true;
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    _allowPop = true;
    showSampleSaved(context, 'Đã thêm giao dịch');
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
    return PopScope(
      canPop: _allowPop || !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Thêm giao dịch')),
        bottomNavigationBar: BottomSaveBar(
          label: 'Lưu giao dịch',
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
                    SegmentedButton<TransactionType>(
                      segments: const [
                        ButtonSegment(
                          value: TransactionType.deposit,
                          icon: Icon(Icons.south_west_rounded),
                          label: Text('Nạp thêm'),
                        ),
                        ButtonSegment(
                          value: TransactionType.withdraw,
                          icon: Icon(Icons.north_east_rounded),
                          label: Text('Rút ra'),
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
                      decoration: const InputDecoration(
                        labelText: 'Tài sản',
                        prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                      ),
                      items: [
                        for (final asset in mockAssets)
                          DropdownMenuItem(
                            value: asset.id,
                            child: Text(asset.name),
                          ),
                      ],
                      onChanged: (v) {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _assetId = v;
                          _dirty = true;
                        });
                      },
                      validator: (v) =>
                          v == null ? 'Vui lòng chọn tài sản' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _amountController,
                      decoration: const InputDecoration(
                        labelText: 'Số tiền',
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
                      controller: _amountController,
                      onChanged: _markDirty,
                    ),
                    const SizedBox(height: 16),
                    DateField(
                      label: 'Ngày giao dịch',
                      value: _date,
                      onTap: _pickDate,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _noteController,
                      decoration: const InputDecoration(
                        labelText: 'Ghi chú (không bắt buộc)',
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
