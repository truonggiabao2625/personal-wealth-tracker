import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/form_validators.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/vnd_input_formatter.dart';
import '../../../data/models/goal.dart';
import '../../../data/repositories/firestore_helpers.dart';
import '../../../data/repositories/goal_repository.dart';
import '../../../shared/widgets/form_helpers.dart';
import '../../../shared/widgets/responsive_center.dart';
import '../widgets/goal_progress_bar.dart';

/// CN19 – Thêm/sửa/xóa mục tiêu tích lũy; CN20 – xem trước số tiền cần
/// để dành mỗi tháng. Truyền [goal] để sửa; để null là thêm mới.
class GoalFormScreen extends StatefulWidget {
  const GoalFormScreen({super.key, this.goal});

  final Goal? goal;

  @override
  State<GoalFormScreen> createState() => _GoalFormScreenState();
}

class _GoalFormScreenState extends State<GoalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _targetController;
  late final TextEditingController _savedController;
  DateTime? _deadline;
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
  }

  @override
  void dispose() {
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
      saved: parseVnd(_savedController.text) ?? 0,
      deadline: _deadline,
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
    final saved = parseVnd(_savedController.text) ?? 0;
    return Goal(
      id: '',
      name: '',
      target: target,
      saved: saved,
      deadline: _deadline,
    );
  }

  /// Dòng xem trước CN20, tính lại mỗi khi người dùng gõ.
  String _previewText(Goal? goal) {
    if (goal == null) return 'Nhập số tiền mục tiêu để xem gợi ý.';
    if (goal.isDone) return 'Bạn đã tích lũy đủ cho mục tiêu này!';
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
                    // CN20 – Xem trước tiến độ và số tiền cần để dành
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: colors.primary.withValues(alpha: 0.35),
                        ),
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
