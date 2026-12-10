import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/form_validators.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/vnd_input_formatter.dart';
import '../../../data/models/asset.dart';
import '../../../data/models/goal.dart';
import '../../../data/repositories/asset_repository.dart';
import '../../../data/repositories/firestore_helpers.dart';
import '../../../data/repositories/goal_repository.dart';
import '../../../shared/widgets/form_helpers.dart';
import '../../../shared/widgets/responsive_center.dart';
import '../../assets/widgets/asset_type_style.dart';
import '../widgets/goal_progress_bar.dart';

/// Thêm/sửa/xóa mục tiêu tích lũy; xem trước số tiền cần
/// để dành mỗi tháng. Truyền [goal] để sửa; để null là thêm mới.
class GoalFormScreen extends StatefulWidget {
  const GoalFormScreen({super.key, this.goal, this.assets});

  final Goal? goal;

  /// Nguồn danh sách tài sản để liên kết; null là đọc từ Firestore.
  /// Test truyền vào để không cần Firebase.
  final Stream<List<Asset>>? assets;

  @override
  State<GoalFormScreen> createState() => _GoalFormScreenState();
}

class _GoalFormScreenState extends State<GoalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _targetController;
  late final TextEditingController _savedController;
  DateTime? _deadline;

  /// Tài sản liên kết; null là tự nhập số đã tích lũy.
  String? _assetId;
  List<Asset> _assets = const [];
  bool _assetsLoaded = false;
  late final StreamSubscription<List<Asset>> _assetsSub;
  bool _dirty = false;
  bool _allowPop = false;
  bool _saving = false;

  bool get _isEdit => widget.goal != null;

  @override
  void initState() {
    super.initState();
    final goal = widget.goal;
    _nameController = TextEditingController(text: goal?.name ?? '');
    _targetController = TextEditingController(
      text: goal == null ? '' : formatThousands(goal.target),
    );
    _savedController = TextEditingController(
      text: goal == null ? '0' : formatThousands(goal.saved),
    );
    _deadline = goal?.deadline;
    _assetId = goal?.assetId;
    _assetsSub = (widget.assets ?? assetRepository.watchAll()).listen(
      (assets) => setState(() {
        _assets = assets;
        _assetsLoaded = true;
      }),
      onError: (_) => setState(() => _assetsLoaded = true),
    );
  }

  /// Tài sản đang liên kết, null nếu không liên kết hoặc tài sản đã bị xóa.
  Asset? get _linkedAsset {
    for (final asset in _assets) {
      if (asset.id == _assetId) return asset;
    }
    return null;
  }

  /// Số đã tích lũy: theo tài sản liên kết, hoặc số nhập tay.
  int get _savedValue {
    final linked = _linkedAsset;
    if (linked != null) return linked.value < 0 ? 0 : linked.value;
    return parseVnd(_savedController.text) ?? 0;
  }

  @override
  void dispose() {
    _assetsSub.cancel();
    _nameController.dispose();
    _targetController.dispose();
    _savedController.dispose();
    super.dispose();
  }

  void _markDirty() {
    setState(() => _dirty = true);
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final picked = await pickDate(
      context,
      initial: _deadline ?? DateTime(now.year + 1, now.month, now.day),
      first: now,
      last: DateTime(now.year + 50),
    );
    if (!mounted || picked == null) return;
    setState(() {
      _deadline = picked;
      _dirty = true;
    });
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final goal = Goal(
      id: widget.goal?.id ?? '',
      name: _nameController.text.trim(),
      target: parseVnd(_targetController.text) ?? 0,
      saved: _savedValue,
      deadline: _deadline,
      assetId: _linkedAsset == null ? null : _assetId,
    );
    try {
      if (_isEdit) {
        await goalRepository.update(goal);
      } else {
        await goalRepository.add(goal);
      }
      if (!mounted) return;
      _allowPop = true;
      showSaved(context, _isEdit ? 'Đã cập nhật mục tiêu' : 'Đã thêm mục tiêu');
      context.pop();
    } on DataFailure catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showError(context, e.message);
    }
  }

  Future<void> _delete() async {
    final goal = widget.goal!;
    final ok = await confirmDelete(context, goal.name);
    if (!mounted || !ok) return;
    setState(() => _saving = true);
    try {
      await goalRepository.delete(goal);
      if (!mounted) return;
      _allowPop = true;
      showSaved(context, 'Đã xóa mục tiêu');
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

  Goal? _previewGoal() {
    final target = parseVnd(_targetController.text) ?? 0;
    if (target <= 0) return null;
    final saved = _savedValue;
    return Goal(
      id: '',
      name: '',
      target: target,
      saved: saved,
      deadline: _deadline,
    );
  }

  /// Dòng xem trước số tiền cần để dành, tính lại mỗi khi người dùng gõ.
  String _previewText(Goal? goal) {
    if (goal == null) return 'Nhập số tiền mục tiêu để xem gợi ý.';
    if (goal.isDone) return 'Bạn đã tích lũy đủ cho mục tiêu này!';
    if (goal.isOverdue(DateTime.now())) {
      return 'Hạn chót đã qua, còn thiếu ${formatVnd(goal.remaining)}. '
          'Chọn hạn chót mới để biết mỗi tháng cần để dành bao nhiêu.';
    }
    final perMonth = goal.monthlyNeeded(DateTime.now());
    if (perMonth == null) {
      return 'Còn thiếu ${formatVnd(goal.remaining)}. '
          'Chọn hạn chót để biết mỗi tháng cần để dành bao nhiêu.';
    }
    return 'Mỗi tháng cần để dành ${formatVnd(perMonth)} '
        'trong ${goal.monthsLeft(DateTime.now())} tháng.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final moneyFormatters = [
      FilteringTextInputFormatter.digitsOnly,
      VndInputFormatter(),
    ];
    final previewGoal = _previewGoal();

    return PopScope(
      canPop: _allowPop || !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEdit ? 'Sửa mục tiêu' : 'Thêm mục tiêu'),
          actions: [
            if (_isEdit)
              IconButton(
                tooltip: 'Xóa mục tiêu',
                icon: Icon(Icons.delete_outline_rounded, color: colors.error),
                onPressed: _delete,
              ),
          ],
        ),
        bottomNavigationBar: BottomSaveBar(
          label: _isEdit ? 'Lưu thay đổi' : 'Thêm mục tiêu',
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
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Tên mục tiêu',
                        hintText: 'Vd. Mua xe máy',
                        prefixIcon: Icon(Icons.flag_outlined),
                      ),
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => _markDirty(),
                      validator: (v) => validateRequired(v, 'tên mục tiêu'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _targetController,
                      decoration: const InputDecoration(
                        labelText: 'Số tiền mục tiêu',
                        prefixIcon: Icon(Icons.track_changes_rounded),
                        suffixText: '₫',
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: moneyFormatters,
                      onChanged: (_) => _markDirty(),
                      validator: validateAmount,
                    ),
                    const SizedBox(height: 10),
                    QuickAmountChips(
                      controller: _targetController,
                      onChanged: _markDirty,
                    ),
                    const SizedBox(height: 16),
                    // Chờ tải xong danh sách tài sản để ô chọn hiện đúng
                    // tài sản đã liên kết.
                    if (_assetsLoaded)
                      _AssetLinkField(
                        assets: _assets,
                        value: _linkedAsset == null ? null : _assetId,
                        onChanged: (id) => setState(() {
                          _assetId = id;
                          _dirty = true;
                        }),
                      ),
                    const SizedBox(height: 16),
                    if (_linkedAsset case final linked?)
                      InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Đã tích lũy được',
                          prefixIcon: Icon(Icons.savings_outlined),
                          helperText: 'Tự cập nhật theo giá trị tài sản '
                              'mỗi khi bạn nạp, rút hoặc sửa giá.',
                          helperMaxLines: 2,
                        ),
                        child: Text(
                          formatVnd(linked.value < 0 ? 0 : linked.value),
                          style: theme.textTheme.bodyLarge,
                        ),
                      )
                    else
                      TextFormField(
                        controller: _savedController,
                        decoration: const InputDecoration(
                          labelText: 'Đã tích lũy được',
                          prefixIcon: Icon(Icons.savings_outlined),
                          suffixText: '₫',
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: moneyFormatters,
                        onChanged: (_) => _markDirty(),
                        validator: validateAmountOrZero,
                      ),
                    const SizedBox(height: 16),
                    DateField(
                      label: 'Hạn chót (không bắt buộc)',
                      value: _deadline,
                      emptyText: 'Không đặt hạn',
                      onTap: _pickDeadline,
                      onClear: () => setState(() {
                        _deadline = null;
                        _dirty = true;
                      }),
                    ),
                    const SizedBox(height: 24),
                    // Xem trước tiến độ và số tiền cần để dành
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colors.tertiaryContainer,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: colors.tertiary),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (previewGoal != null) ...[
                            Row(
                              children: [
                                Text(
                                  'Tiến độ dự kiến',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '${(previewGoal.progress * 100).round()}%',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: colors.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            GoalProgressBar(progress: previewGoal.progress),
                            const SizedBox(height: 12),
                          ],
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.lightbulb_outline_rounded,
                                  color: colors.primary),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _previewText(previewGoal),
                                  style: theme.textTheme.bodyMedium
                                      ?.copyWith(height: 1.4),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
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

/// Ô chọn tài sản để góp vào mục tiêu. "Không liên kết" là tự nhập tay.
class _AssetLinkField extends StatelessWidget {
  const _AssetLinkField({
    required this.assets,
    required this.value,
    required this.onChanged,
  });

  final List<Asset> assets;
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String?>(
      initialValue: value,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Góp từ tài sản (không bắt buộc)',
        prefixIcon: Icon(Icons.link_rounded),
      ),
      items: [
        const DropdownMenuItem<String?>(
          value: null,
          child: Text(
            'Không liên kết, tự nhập số tiền',
            overflow: TextOverflow.ellipsis,
          ),
        ),
        for (final asset in assets)
          DropdownMenuItem<String?>(
            value: asset.id,
            child: Row(
              children: [
                Icon(asset.type.icon, size: 18, color: asset.type.color(context)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${asset.name} · ${formatVnd(asset.value)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
      ],
      onChanged: (id) {
        HapticFeedback.selectionClick();
        onChanged(id);
      },
    );
  }
}
