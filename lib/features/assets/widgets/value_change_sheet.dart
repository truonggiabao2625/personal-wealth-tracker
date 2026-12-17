import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/utils/formatters.dart';
import '../../../data/models/asset_transaction.dart';
import '../../../l10n/l10n.dart';

/// Hỏi vì sao giá trị tài sản đổi từ [from] sang [to], để app không tính nhầm
/// việc sửa số hay tiêu tiền thành lãi/lỗ.
/// Trả về null nếu người dùng đóng bảng mà không chọn.
Future<ValueChangeReason?> askValueChangeReason(
  BuildContext context, {
  required int from,
  required int to,
}) {
  final isUp = to > from;
  return showModalBottomSheet<ValueChangeReason>(
    context: context,
    // Cho bảng cao theo nội dung, để chữ to vẫn thấy đủ ba lựa chọn.
    isScrollControlled: true,
    builder: (context) {
      final theme = Theme.of(context);
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.valueChangeTitle, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      t.valueChangeRange(formatVnd(from), formatVnd(to)),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              _ReasonTile(
                reason: ValueChangeReason.price,
                icon: isUp
                    ? Icons.trending_up_rounded
                    : Icons.trending_down_rounded,
                title: isUp ? t.reasonPriceUp : t.reasonPriceDown,
                subtitle: t.reasonPriceHint,
              ),
              _ReasonTile(
                reason: ValueChangeReason.money,
                icon: isUp
                    ? Icons.south_west_rounded
                    : Icons.north_east_rounded,
                title: isUp ? t.reasonMoneyIn : t.reasonMoneyOut,
                subtitle: t.reasonMoneyHint,
              ),
              _ReasonTile(
                reason: ValueChangeReason.mistake,
                icon: Icons.edit_outlined,
                title: t.reasonMistake,
                subtitle: t.reasonMistakeHint,
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Một lựa chọn trong bảng; bấm vào là chọn và đóng bảng.
class _ReasonTile extends StatelessWidget {
  const _ReasonTile({
    required this.reason,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final ValueChangeReason reason;
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      onTap: () {
        HapticFeedback.selectionClick();
        Navigator.pop(context, reason);
      },
    );
  }
}
