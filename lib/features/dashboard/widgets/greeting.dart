import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../auth/data/auth_repository.dart';

/// Lời chào theo khung giờ kèm tên người đăng nhập.
class Greeting extends StatelessWidget {
  const Greeting({
    super.key,
    required this.hasNotifications,
    required this.onOpenNotifications,
  });

  final bool hasNotifications;
  final VoidCallback onOpenNotifications;

  String _greetingText(int hour) {
    if (hour < 12) return t.goodMorning;
    if (hour < 18) return t.goodAfternoon;
    return t.goodEvening;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greetingText(DateTime.now().hour),
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              // Nghe userChanges để tên đổi ở Cài đặt hiện ngay ở đây.
              StreamBuilder(
                stream: authRepository.userChanges(),
                initialData: authRepository.currentUser,
                builder: (context, snapshot) {
                  final name = snapshot.data?.displayName?.trim() ?? '';
                  return Text(
                    name.isNotEmpty ? name : t.there,
                    style: theme.textTheme.headlineSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  );
                },
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          tooltip: t.remindersTooltip,
          onPressed: onOpenNotifications,
          icon: Badge(
            isLabelVisible: hasNotifications,
            smallSize: 8,
            backgroundColor: theme.colorScheme.tertiary,
            child: const Icon(Icons.notifications_none_rounded),
          ),
        ),
      ],
    );
  }
}
