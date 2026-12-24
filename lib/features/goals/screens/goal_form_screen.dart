import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/utils/form_validators.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/asset.dart';
import '../../../data/models/goal.dart';
import '../../../data/repositories/asset_repository.dart';
import '../../../data/repositories/goal_repository.dart';
import '../../../shared/widgets/edit_form_mixin.dart';
import '../../../shared/widgets/form_helpers.dart';
import '../../../shared/widgets/live_data_mixin.dart';
import '../../assets/widgets/asset_type_style.dart';
import '../widgets/goal_progress_bar.dart';
import '../../../l10n/l10n.dart';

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

class _GoalFormScreenState extends State<GoalFormScreen>
    with LiveDataMixin, EditFormMixin {
  late final TextEditingController _nameController;
  late final TextEditingController _targetController;
  late final TextEditingController _savedController;
  DateTime? _deadline;

  /// Tài sản liên kết; null là tự nhập số đã tích lũy.
  String? _assetId;

  /// null nghĩa là chưa tải được danh sách tài sản.
  List<Asset>? _assets;

  bool get _isEdit => widget.goal != null;

  @override
  void listenToData() {
    listen(
      widget.assets ?? assetRepository.watchAll(),
      (data) => _assets = data,
      onError: () {},
    );
  }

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
  }

  /// Tài sản đang liên kết, null nếu không liên kết hoặc tài sản đã bị xóa.
  Asset? get _linkedAsset {
    for (final asset in _assets ?? const <Asset>[]) {
      if (asset.id == _assetId) return asset;
    }
    return null;
  }

  /// Số đã tích lũy: theo tài sản liên kết, hoặc số nhập tay.
  int get _savedValue {
    final linked = _linkedAsset;
    if (linked != null) return savedFromAsset(linked);
    return parseVnd(_savedController.text) ?? 0;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _savedController.dispose();
    super.dispose();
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
    _deadline = picked;
    markDirty();
  }

  Future<void> _save() async {
    if (!readyToSave()) return;
    final goal = Goal(
      id: widget.goal?.id ?? '',
      name: _nameController.text.trim(),
      target: parseVnd(_targetController.text) ?? 0,
      saved: _savedValue,
      deadline: _deadline,
      assetId: goalLinkToSave(_assetId, _assets),
    );
    if (_isEdit) {
      await submit(() => goalRepository.update(goal), t.goalUpdated);
    } else {
      await submit(() => goalRepository.add(goal), t.goalAdded);
    }
  }

  Future<void> _delete() async {
    final goal = widget.goal!;
    final ok = await confirmDelete(context, goal.name);
    if (!mounted || !ok) return;
    await submit(() => goalRepository.delete(goal), t.goalDeleted);
  }

  /// Mục tiêu tạm từ các ô đang nhập, chỉ để xem trước tiến độ.
  Goal? _previewGoal() {
    final target = parseVnd(_targetController.text) ?? 0;
    if (target <= 0) return null;
    return Goal(
      id: '',
      name: '',
      target: target,
      saved: _savedValue,
      deadline: _deadline,
    );
  }

  /// Dòng xem trước số tiền cần để dành, tính lại mỗi khi người dùng gõ.
  String _previewText(Goal? goal) {
    if (goal == null) return t.previewEnterTarget;
    if (goal.isDone) return t.previewDone;
    if (goal.isOverdue(DateTime.now())) {
      return t.previewOverdue(formatVnd(goal.remaining));
    }
    final perMonth = goal.monthlyNeeded(DateTime.now());
    if (perMonth == null) {
      return t.previewNoDeadline(formatVnd(goal.remaining));
    }
    return t.previewMonthly(
      formatVnd(perMonth),
      goal.monthsLeft(DateTime.now())!,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final previewGoal = _previewGoal();

    return buildForm(
      title: _isEdit ? t.editGoal : t.addGoal,
      saveLabel: _isEdit ? t.saveChanges : t.addGoal,
      onSave: _save,
      deleteLabel: _isEdit ? t.deleteGoal : null,
      onDelete: _delete,
      children: [
        TextFormField(
          controller: _nameController,
          decoration: InputDecoration(
            labelText: t.goalName,
            hintText: t.goalNameHint,
            prefixIcon: Icon(Icons.flag_outlined),
          ),
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          onChanged: (_) => markDirty(),
          validator: (v) => validateRequired(v, t.goalNameLower),
        ),
        const SizedBox(height: 16),
        MoneyField(
          controller: _targetController,
          label: t.goalTarget,
          icon: Icons.track_changes_rounded,
          onChanged: markDirty,
          validator: validateAmount,
        ),
        const SizedBox(height: 10),
        QuickAmountChips(controller: _targetController, onChanged: markDirty),
        const SizedBox(height: 16),
        // Chờ tải xong danh sách tài sản để ô chọn hiện đúng
        // tài sản đã liên kết.
        if (_assets case final assets?)
          _AssetLinkField(
            assets: assets,
            value: _linkedAsset == null ? null : _assetId,
            onChanged: (id) {
              _assetId = id;
              markDirty();
            },
          ),
        const SizedBox(height: 16),
        if (_linkedAsset case final linked?)
          InputDecorator(
            decoration: InputDecoration(
              labelText: t.savedSoFar,
              prefixIcon: Icon(Icons.savings_outlined),
              helperText: t.linkedSavedHelper,
              helperMaxLines: 2,
            ),
            child: Text(
              formatVnd(savedFromAsset(linked)),
              style: theme.textTheme.bodyLarge,
            ),
          )
        else
          MoneyField(
            controller: _savedController,
            label: t.savedSoFar,
            icon: Icons.savings_outlined,
            onChanged: markDirty,
            validator: validateAmountOrZero,
          ),
        const SizedBox(height: 16),
        DateField(
          label: t.deadlineOptional,
          value: _deadline,
          emptyText: t.noDeadline,
          onTap: _pickDeadline,
          onClear: () {
            _deadline = null;
            markDirty();
          },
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
                      t.projectedProgress,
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
                  Icon(Icons.lightbulb_outline_rounded, color: colors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _previewText(previewGoal),
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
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
      decoration: InputDecoration(
        labelText: t.linkAssetOptional,
        prefixIcon: Icon(Icons.link_rounded),
      ),
      items: [
        DropdownMenuItem<String?>(
          value: null,
          child: Text(t.noLinkManual, overflow: TextOverflow.ellipsis),
        ),
        for (final asset in assets)
          DropdownMenuItem<String?>(
            value: asset.id,
            child: Row(
              children: [
                Icon(
                  asset.type.icon,
                  size: 18,
                  color: asset.type.color(context),
                ),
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
