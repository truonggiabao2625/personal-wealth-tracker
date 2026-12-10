import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/notifications/reminder_service.dart';
import '../../../data/models/user_preferences.dart';
import '../../../data/repositories/firestore_helpers.dart';
import '../../../data/repositories/preferences_repository.dart';
import '../../../shared/widgets/form_helpers.dart';

/// Bật/tắt và chọn lịch nhắc tích lũy hằng tháng.
class ReminderTile extends StatefulWidget {
  const ReminderTile({super.key, this.preferences});

  /// Để test truyền dữ liệu giả; mặc định đọc từ Firestore.
  final Stream<UserPreferences>? preferences;

  @override
  State<ReminderTile> createState() => _ReminderTileState();
}

class _ReminderTileState extends State<ReminderTile> {
  StreamSubscription<UserPreferences>? _sub;
  MonthlyReminder? _reminder;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _sub = (widget.preferences ?? preferencesRepository.watch()).listen(
      (p) => setState(() => _reminder = p.reminder),
      onError: (_) {},
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _save(MonthlyReminder? reminder) async {
    setState(() => _busy = true);
    try {
      await preferencesRepository.setReminder(reminder);
      if (!mounted) return;
      setState(() => _reminder = reminder);
      showSaved(
        context,
        reminder == null ? 'Đã tắt nhắc tích lũy' : 'Sẽ nhắc ${reminder.label}',
      );
    } on DataFailure catch (e) {
      if (mounted) showError(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _turnOn() async {
    HapticFeedback.selectionClick();
    final allowed = await reminderService.requestPermission();
    if (!mounted) return;
    if (!allowed) {
      showError(
        context,
        'FinVault chưa được phép gửi thông báo. Hãy bật trong '
        'Cài đặt điện thoại → Ứng dụng → FinVault → Thông báo.',
      );
      return;
    }
    await _edit(
      _reminder ?? MonthlyReminder(day: DateTime.now().day.clamp(1, 28)),
    );
  }

  Future<void> _edit(MonthlyReminder current) async {
    final picked = await showDialog<MonthlyReminder>(
      context: context,
      builder: (_) => _ReminderDialog(initial: current),
    );
    if (picked != null && picked != _reminder) await _save(picked);
  }

  @override
  Widget build(BuildContext context) {
    final reminder = _reminder;
    return ListTile(
      leading: Icon(
        reminder == null
            ? Icons.notifications_off_outlined
            : Icons.notifications_active_outlined,
      ),
      title: const Text('Nhắc tích lũy hằng tháng'),
      subtitle: Text(reminder?.label ?? 'Đang tắt'),
      onTap: _busy
          ? null
          : () => reminder == null ? _turnOn() : _edit(reminder),
      trailing: Switch(
        value: reminder != null,
        onChanged: _busy
            ? null
            : (on) {
                if (on) {
                  _turnOn();
                } else {
                  HapticFeedback.selectionClick();
                  _save(null);
                }
              },
      ),
    );
  }
}

class _ReminderDialog extends StatefulWidget {
  const _ReminderDialog({required this.initial});

  final MonthlyReminder initial;

  @override
  State<_ReminderDialog> createState() => _ReminderDialogState();
}

class _ReminderDialogState extends State<_ReminderDialog> {
  late int _day = widget.initial.day;
  late TimeOfDay _time = TimeOfDay(
    hour: widget.initial.hour,
    minute: widget.initial.minute,
  );

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _time,
      helpText: 'Giờ nhắc',
      cancelText: 'Hủy',
      confirmText: 'Chọn',
      // Giờ 24h cho quen với người Việt.
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (t != null) setState(() => _time = t);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      icon: const Icon(Icons.notifications_active_outlined),
      title: const Text('Lịch nhắc tích lũy'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<int>(
            initialValue: _day,
            decoration: const InputDecoration(labelText: 'Ngày trong tháng'),
            menuMaxHeight: 320,
            items: [
              for (var d = 1; d <= 28; d++)
                DropdownMenuItem(value: d, child: Text('Ngày $d')),
            ],
            onChanged: (v) => setState(() => _day = v ?? _day),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: _pickTime,
            borderRadius: BorderRadius.circular(12),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Giờ nhắc',
                suffixIcon: Icon(Icons.schedule_rounded),
              ),
              child: Text(
                '${_time.hour.toString().padLeft(2, '0')}:'
                '${_time.minute.toString().padLeft(2, '0')}',
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Chỉ có ngày 1–28 để tháng nào cũng nhắc được.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () => Navigator.pop(
            context,
            MonthlyReminder(day: _day, hour: _time.hour, minute: _time.minute),
          ),
          child: const Text('Lưu'),
        ),
      ],
    );
  }
}
