import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_links.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../data/models/user_preferences.dart';
import '../../../data/repositories/firestore_helpers.dart';
import '../../../shared/widgets/form_helpers.dart';
import '../../../shared/widgets/open_link.dart';
import '../../../shared/widgets/responsive_center.dart';
import '../../auth/data/auth_repository.dart';
import '../widgets/account_dialogs.dart';
import '../widgets/reminder_tile.dart';
import '../widgets/delete_account_dialog.dart';
import '../widgets/export_tile.dart';

/// TV1 + TV4: hồ sơ, khóa app, thông báo, dark mode, ngôn ngữ, xóa tài khoản.
/// Hiện đã có: thông tin người đăng nhập, giao diện sáng/tối, đổi tên,
/// đổi mật khẩu, Đăng xuất và Xóa tài khoản (TV1).
/// TV4 thêm các mục tiện ích bằng `_SectionTitle` + `Card` giống nhóm "Tài khoản".
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmSignOut(BuildContext context) async {
    HapticFeedback.lightImpact();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.logout_rounded),
        title: const Text('Đăng xuất?'),
        content: const Text('Bạn sẽ cần đăng nhập lại để dùng ứng dụng.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
    // Đăng xuất xong, router `redirect` sẽ đưa về màn Đăng nhập.
    if (ok == true) await authRepository.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt')),
      body: StreamBuilder<User?>(
        stream: authRepository.userChanges(),
        initialData: authRepository.currentUser,
        builder: (context, snapshot) {
          final user = snapshot.data;
          final name = user?.displayName?.trim() ?? '';
          final email = user?.email ?? '';

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              ResponsiveCenter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ProfileCard(
                      name: name,
                      email: email,
                      verified: user?.emailVerified ?? false,
                    ),
                    const SizedBox(height: 28),
                    const _SectionTitle('Giao diện'),
                    const Card(
                      clipBehavior: Clip.antiAlias,
                      child: _ThemeTile(),
                    ),
                    const SizedBox(height: 28),
                    const _SectionTitle('Nhắc nhở'),
                    const Card(
                      clipBehavior: Clip.antiAlias,
                      child: ReminderTile(),
                    ),
                    const SizedBox(height: 28),
                    const _SectionTitle('Dữ liệu'),
                    const Card(
                      clipBehavior: Clip.antiAlias,
                      child: ExportTile(),
                    ),
                    const SizedBox(height: 28),
                    const _SectionTitle('Thông tin'),
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.privacy_tip_outlined),
                            title: const Text('Chính sách quyền riêng tư'),
                            trailing: const Icon(Icons.open_in_new_rounded),
                            onTap: () =>
                                openLink(context, AppLinks.privacyPolicy),
                          ),
                          const Divider(indent: 56),
                          const ListTile(
                            leading: Icon(Icons.mail_outline_rounded),
                            title: Text('Liên hệ hỗ trợ'),
                            subtitle: Text(AppLinks.contactEmail),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    const _SectionTitle('Tài khoản'),
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.badge_outlined),
                            title: const Text('Đổi tên hiển thị'),
                            subtitle: Text(
                              name.isEmpty ? 'Chưa đặt tên' : name,
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => showEditNameDialog(context, name),
                          ),
                          const Divider(indent: 56),
                          // Tài khoản Google không có mật khẩu trong FinVault.
                          if (authRepository.hasPassword) ...[
                            ListTile(
                              leading: const Icon(Icons.password_rounded),
                              title: const Text('Đổi mật khẩu'),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => showChangePasswordDialog(context),
                            ),
                            const Divider(indent: 56),
                          ],
                          ListTile(
                            leading: const Icon(Icons.logout_rounded),
                            title: const Text('Đăng xuất'),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => _confirmSignOut(context),
                          ),
                          const Divider(indent: 56),
                          ListTile(
                            leading: Icon(
                              Icons.delete_forever_rounded,
                              color: colors.error,
                            ),
                            title: Text(
                              'Xóa tài khoản',
                              style: TextStyle(color: colors.error),
                            ),
                            subtitle: const Text(
                              'Xóa vĩnh viễn tài khoản và toàn bộ dữ liệu',
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => showDeleteAccountDialog(context),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Thẻ hồ sơ: ảnh đại diện chữ cái đầu, họ tên và email.
class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.name,
    required this.email,
    required this.verified,
  });

  final String name;
  final String email;
  final bool verified;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        // Thẻ phẳng, viền đen dày kiểu tối giản.
        color: colors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.primary, width: 1.5),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: colors.primary,
            foregroundColor: colors.onPrimary,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: colors.onPrimary,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isNotEmpty ? name : 'Chưa đặt tên',
                  style: theme.textTheme.titleLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (verified) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_rounded,
                        size: 15,
                        color: colors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Đã xác thực email',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tiêu đề nhỏ cho từng nhóm mục cài đặt.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        text.toUpperCase(),
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Chọn giao diện: theo điện thoại, sáng hoặc tối.
class _ThemeTile extends StatelessWidget {
  const _ThemeTile();

  static ThemePreference _current(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return ThemePreference.light;
      case ThemeMode.dark:
        return ThemePreference.dark;
      case ThemeMode.system:
        return ThemePreference.system;
    }
  }

  static IconData _icon(ThemePreference theme) {
    switch (theme) {
      case ThemePreference.system:
        return Icons.brightness_auto_rounded;
      case ThemePreference.light:
        return Icons.light_mode_outlined;
      case ThemePreference.dark:
        return Icons.dark_mode_outlined;
    }
  }

  Future<void> _choose(BuildContext context, ThemePreference current) async {
    HapticFeedback.selectionClick();
    final picked = await showModalBottomSheet<ThemePreference>(
      context: context,
      // Hiện trên cả thanh tab bên dưới.
      useRootNavigator: true,
      builder: (sheetContext) => SafeArea(
        child: RadioGroup<ThemePreference>(
          groupValue: current,
          onChanged: (v) => Navigator.pop(sheetContext, v),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Giao diện',
                    style: Theme.of(sheetContext).textTheme.titleLarge,
                  ),
                ),
              ),
              for (final theme in ThemePreference.values)
                RadioListTile<ThemePreference>(
                  value: theme,
                  title: Text(theme.label),
                  secondary: Icon(_icon(theme)),
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
    if (picked == null || picked == current) return;
    try {
      await themeController.set(picked);
    } on DataFailure catch (e) {
      if (context.mounted) showError(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeController,
      builder: (context, mode, _) {
        final current = _current(mode);
        return ListTile(
          leading: Icon(_icon(current)),
          title: const Text('Giao diện sáng/tối'),
          subtitle: Text(current.label),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => _choose(context, current),
        );
      },
    );
  }
}
