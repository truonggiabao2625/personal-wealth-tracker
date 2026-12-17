import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/vnd_input_formatter.dart';
import '../../l10n/l10n.dart';

// Các mảnh giao diện dùng chung cho form thêm/sửa (tài sản, giao dịch,
// mục tiêu).

/// Báo đã lưu kèm phản hồi xúc giác nhẹ và icon xác nhận.
/// [synced] = false: mới lưu trên máy, báo thêm là sẽ đồng bộ khi có mạng.
void showSaved(BuildContext context, String message, {bool synced = true}) {
  HapticFeedback.mediumImpact();
  final accent = Theme.of(context).colorScheme.tertiary;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          Icon(
            synced ? Icons.check_circle_rounded : Icons.cloud_off_rounded,
            color: accent,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(synced ? message : '$message. ${t.willSyncLater}'),
          ),
        ],
      ),
    ),
  );
}

/// Báo lỗi (vd. lưu thất bại) bằng SnackBar.
void showError(BuildContext context, String message) {
  HapticFeedback.heavyImpact();
  final colors = Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: colors.errorContainer,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      ),
    ),
  );
}

/// Hộp thoại xác nhận xóa. Trả true nếu người dùng chọn Xóa.
Future<bool> confirmDelete(BuildContext context, String itemName) async {
  HapticFeedback.heavyImpact();
  final colors = Theme.of(context).colorScheme;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: Icon(Icons.delete_outline_rounded, color: colors.error),
      title: Text(t.deleteQuestion),
      content: Text(t.deleteConfirm(itemName)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(t.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 44),
            backgroundColor: colors.error,
            foregroundColor: colors.onError,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: Text(t.delete),
        ),
      ],
    ),
  );
  return ok == true;
}

/// Hộp thoại xác nhận thoát khi biểu mẫu đang có thay đổi chưa lưu.
Future<bool> confirmDiscardChanges(BuildContext context) async {
  final colors = Theme.of(context).colorScheme;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: Icon(Icons.edit_off_rounded, color: colors.primary),
      title: Text(t.discardTitle),
      content: Text(
        t.discardMessage,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(t.stay),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () => Navigator.pop(context, true),
          child: Text(t.leave),
        ),
      ],
    ),
  );
  return ok == true;
}

/// Mở lịch chọn ngày (tiếng Việt, ngày/tháng/năm theo locale của app).
Future<DateTime?> pickDate(
  BuildContext context, {
  required DateTime initial,
  required DateTime first,
  required DateTime last,
}) {
  // Lịch chỉ nhận ngày (bỏ giờ) và ngày đang chọn phải nằm trong khoảng,
  // nếu không sẽ lỗi. Vd. sửa mục tiêu có hạn chót hôm nay hoặc đã qua.
  DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);
  final firstDay = day(first);
  final lastDay = day(last);
  var initialDay = day(initial);
  if (initialDay.isBefore(firstDay)) initialDay = firstDay;
  if (initialDay.isAfter(lastDay)) initialDay = lastDay;
  return showDatePicker(
    context: context,
    initialDate: initialDay,
    firstDate: firstDay,
    lastDate: lastDay,
    helpText: t.pickDate,
    cancelText: t.cancel,
    confirmText: t.choose,
    fieldLabelText: t.dateLabel,
    errorFormatText: t.dateInvalid,
    errorInvalidText: t.dateOutOfRange,
  );
}

/// Ô hiển thị ngày đã chọn, bấm vào để mở lịch. [onClear] để xóa ngày.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.onClear,
    this.emptyText,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onTap;
  final VoidCallback? onClear;
  /// Chữ hiện khi chưa chọn ngày; mặc định "Chưa chọn".
  final String? emptyText;

  @override
  Widget build(BuildContext context) {
    final date = value;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.event_rounded),
          suffixIcon: date != null && onClear != null
              ? IconButton(
                  tooltip: t.clearDate,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    onClear!();
                  },
                )
              : Icon(Icons.chevron_right_rounded, color: muted),
        ),
        child: Text(
          date == null ? emptyText ?? t.notSelected : formatDate(date),
          style: date == null
              ? Theme.of(context).textTheme.bodyLarge?.copyWith(color: muted)
              : null,
        ),
      ),
    );
  }
}

/// Hàng nút chọn nhanh mức tiền phổ biến (cộng dồn vào ô nhập số tiền).
class QuickAmountChips extends StatelessWidget {
  const QuickAmountChips({
    super.key,
    required this.controller,
    this.onChanged,
  });

  final TextEditingController controller;
  final VoidCallback? onChanged;

  static const _presets = <(String label, int amount)>[
    ('+500K', 500000),
    ('+1 tr', 1000000),
    ('+5 tr', 5000000),
    ('+10 tr', 10000000),
    ('+50 tr', 50000000),
  ];

  void _addAmount(int delta) {
    HapticFeedback.selectionClick();
    final current = parseVnd(controller.text) ?? 0;
    final next = current + delta;
    if ('$next'.length > maxVndDigits) return;
    final formatted = formatThousands(next);
    controller.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
    onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < _presets.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            ActionChip(
              label: Text(_presets[i].$1),
              onPressed: () => _addAmount(_presets[i].$2),
            ),
          ],
        ],
      ),
    );
  }
}

/// Nút Lưu cố định ở đáy màn hình form, có viền phân tách nhẹ và
/// giới hạn độ rộng trên màn hình lớn. [loading] = true thì khóa nút và
/// hiện vòng quay để không bấm lưu hai lần.
class BottomSaveBar extends StatelessWidget {
  const BottomSaveBar({
    super.key,
    required this.label,
    required this.onSave,
    this.loading = false,
  });

  final String label;
  final VoidCallback onSave;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainerLow,
      child: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: colors.outlineVariant)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: loading
                      ? null
                      : () {
                          HapticFeedback.lightImpact();
                          onSave();
                        },
                  icon: loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check_rounded),
                  label: Text(label),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
