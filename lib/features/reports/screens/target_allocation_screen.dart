import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../data/models/asset.dart';
import '../../../data/repositories/firestore_helpers.dart';
import '../../../data/repositories/preferences_repository.dart';
import '../../../shared/widgets/form_helpers.dart';
import '../../../shared/widgets/responsive_center.dart';
import '../../assets/widgets/asset_type_style.dart';

/// Đặt tỷ trọng mong muốn cho từng loại tài sản (tổng phải đúng 100%),
/// vd. 40% vàng, 30% tiết kiệm, 30% chứng khoán.
/// Truyền [initial] là tỷ trọng đang lưu.
class TargetAllocationScreen extends StatefulWidget {
  const TargetAllocationScreen({super.key, this.initial = const {}});

  final Map<AssetType, int> initial;

  @override
  State<TargetAllocationScreen> createState() => _TargetAllocationScreenState();
}

class _TargetAllocationScreenState extends State<TargetAllocationScreen> {
  static const _step = 5;
  late final Map<AssetType, int> _targets = {...widget.initial};
  bool _saving = false;

  int get _sum => _targets.values.fold(0, (a, b) => a + b);

  void _change(AssetType type, int delta) {
    final next = ((_targets[type] ?? 0) + delta).clamp(0, 100);
    if (delta > 0 && _sum - (_targets[type] ?? 0) + next > 100) return;
    HapticFeedback.selectionClick();
    setState(() => _targets[type] = next);
  }

  Future<void> _save() async {
    if (_saving) return;
    final sum = _sum;
    if (sum != 0 && sum != 100) {
      showError(context, 'Tổng tỷ trọng phải đúng 100% (đang là $sum%).');
      return;
    }
    setState(() => _saving = true);
    try {
      await preferencesRepository.setTargetAllocation(_targets);
      if (!mounted) return;
      showSaved(
        context,
        sum == 0 ? 'Đã bỏ tỷ trọng mục tiêu' : 'Đã lưu tỷ trọng mục tiêu',
      );
      context.pop();
    } on DataFailure catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showError(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final sum = _sum;
    final ok = sum == 100 || sum == 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tỷ trọng mục tiêu'),
        actions: [
          if (sum > 0)
            TextButton(
              onPressed: () => setState(_targets.clear),
              child: const Text('Đặt lại'),
            ),
        ],
      ),
      bottomNavigationBar: BottomSaveBar(
        label: 'Lưu tỷ trọng',
        onSave: _save,
        loading: _saving,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          ResponsiveCenter(
            maxWidth: 600,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Chọn tỷ lệ bạn muốn giữ cho từng loại tài sản. App sẽ '
                  'cảnh báo khi danh mục lệch quá 5 điểm % so với mục tiêu.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: ok
                        ? colors.surfaceContainer
                        : colors.tertiaryContainer,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: ok ? colors.outlineVariant : colors.tertiary,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text('Tổng', style: theme.textTheme.titleSmall),
                      const Spacer(),
                      Text(
                        '$sum%',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: ok ? colors.onSurface : colors.tertiary,
                        ),
                      ),
                      if (!ok) ...[
                        const SizedBox(width: 8),
                        Text(
                          sum < 100 ? 'còn thiếu ${100 - sum}%' : '',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (var i = 0; i < AssetType.values.length; i++) ...[
                        if (i > 0) const Divider(indent: 72),
                        _TargetRow(
                          type: AssetType.values[i],
                          percent: _targets[AssetType.values[i]] ?? 0,
                          canIncrease: sum + _step <= 100,
                          onMinus: () => _change(AssetType.values[i], -_step),
                          onPlus: () => _change(AssetType.values[i], _step),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TargetRow extends StatelessWidget {
  const _TargetRow({
    required this.type,
    required this.percent,
    required this.canIncrease,
    required this.onMinus,
    required this.onPlus,
  });

  final AssetType type;
  final int percent;
  final bool canIncrease;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          AssetTypeIcon(type: type, size: 40),
          const SizedBox(width: 14),
          Expanded(child: Text(type.label, style: theme.textTheme.titleSmall)),
          IconButton(
            tooltip: 'Giảm ${type.label}',
            onPressed: percent > 0 ? onMinus : null,
            icon: const Icon(Icons.remove_rounded),
          ),
          SizedBox(
            width: 48,
            child: Text(
              '$percent%',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall,
            ),
          ),
          IconButton(
            tooltip: 'Tăng ${type.label}',
            onPressed: canIncrease ? onPlus : null,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }
}
