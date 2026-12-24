import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/vnd_input_formatter.dart';
import '../../data/models/model_utils.dart';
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

/// Hộp thoại hỏi lại trước khi làm: nút Hủy và nút [confirmLabel].
/// Trả true nếu người dùng đồng ý. [danger] thì tô đỏ (vd. xóa).
Future<bool> confirmDialog(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
  bool danger = false,
}) async {
  final colors = Theme.of(context).colorScheme;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: Icon(icon, color: danger ? colors.error : colors.primary),
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(cancelLabel ?? t.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 44),
            backgroundColor: danger ? colors.error : null,
            foregroundColor: danger ? colors.onError : null,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  // null khi người dùng bấm ra ngoài để đóng: coi như không đồng ý.
  return ok == true;
}

/// Hỏi lại trước khi xóa.
Future<bool> confirmDelete(BuildContext context, String itemName) {
  HapticFeedback.heavyImpact();
  return confirmDialog(
    context,
    icon: Icons.delete_outline_rounded,
    title: t.deleteQuestion,
    message: t.deleteConfirm(itemName),
    confirmLabel: t.delete,
    danger: true,
  );
}

/// Hỏi lại khi thoát mà biểu mẫu đang có thay đổi chưa lưu.
Future<bool> confirmDiscardChanges(BuildContext context) {
  return confirmDialog(
    context,
    icon: Icons.edit_off_rounded,
    title: t.discardTitle,
    message: t.discardMessage,
    cancelLabel: t.stay,
    confirmLabel: t.leave,
  );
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
  final firstDay = dateOnly(first);
  final lastDay = dateOnly(last);
  var initialDay = dateOnly(initial);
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

/// Vòng xoay nhỏ đặt trong nút hoặc cuối dòng khi đang xử lý.
class SmallSpinner extends StatelessWidget {
  const SmallSpinner({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 18,
      height: 18,
      child: CircularProgressIndicator(strokeWidth: 2, color: color),
    );
  }
}

/// Ô nhập số tiền: chỉ nhận chữ số, tự thêm dấu chấm ngăn hàng nghìn.
class MoneyField extends StatelessWidget {
  const MoneyField({
    super.key,
    required this.controller,
    required this.label,
    required this.onChanged,
    this.icon,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final VoidCallback onChanged;

  /// Biểu tượng đầu ô; để trống thì hiện ký hiệu ₫.
  final IconData? icon;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: icon == null ? const _DongSign() : Icon(icon),
        // Đã có ký hiệu ₫ ở đầu ô thì không lặp lại ở cuối.
        suffixText: icon == null ? null : '₫',
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        VndInputFormatter(),
      ],
      onChanged: (_) => onChanged(),
      validator: validator,
    );
  }
}

/// Ký hiệu ₫ đặt ở chỗ biểu tượng của ô nhập.
class _DongSign extends StatelessWidget {
  const _DongSign();

  @override
  Widget build(BuildContext context) {
    return Center(
      widthFactor: 1,
      child: Text(
        '₫',
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    );
  }
}

/// Hàng nút chọn nhanh mức tiền phổ biến (cộng dồn vào ô nhập số tiền).
class QuickAmountChips extends StatelessWidget {
  const QuickAmountChips({super.key, required this.controller, this.onChanged});

  final TextEditingController controller;
  final VoidCallback? onChanged;

  static const _presets = [500000, 1000000, 5000000, 10000000, 50000000];

  /// 500000 -> "+500K", 5000000 -> "+5 tr" (tiếng Anh là "+5M").
  String _label(int amount) => amount < 1000000
      ? '+${amount ~/ 1000}K'
      : t.plusMillions(amount ~/ 1000000);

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
        spacing: 8,
        children: [
          for (final amount in _presets)
            ActionChip(
              label: Text(_label(amount)),
              onPressed: () => _addAmount(amount),
            ),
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
                      ? const SmallSpinner()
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
