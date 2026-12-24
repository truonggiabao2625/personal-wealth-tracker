import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_links.dart';
import '../../../core/constants/app_version.dart';
import '../../../core/l10n/language_controller.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../data/models/user_preferences.dart';
import '../../../data/repositories/firestore_helpers.dart';
import '../../../shared/widgets/divided_card.dart';
import '../../../shared/widgets/form_helpers.dart';
import '../../../shared/widgets/open_link.dart';
import '../../../shared/widgets/page_list.dart';
import '../../auth/data/auth_repository.dart';
import '../widgets/account_dialogs.dart';
import '../widgets/reminder_tile.dart';
import '../widgets/delete_account_dialog.dart';
import '../widgets/export_tile.dart';
import '../widgets/feedback_tile.dart';
import '../../../l10n/l10n.dart';

/// TV1 + TV4: hồ sơ, giao diện sáng/tối, ngôn ngữ, nhắc tích lũy, xuất dữ
/// liệu, thông tin app và tài khoản.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmSignOut(BuildContext context) async {
    HapticFeedback.lightImpact();
    final ok = await confirmDialog(
      context,
      icon: Icons.logout_rounded,
      title: t.signOutQuestion,
      message: t.signOutMessage,
      confirmLabel: t.signOut,
    );
    // Đăng xuất xong, router `redirect` sẽ đưa về màn Đăng nhập.
    if (ok) await authRepository.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(t.navSettings)),
      body: StreamBuilder<User?>(
        stream: authRepository.userChanges(),
        initialData: authRepository.currentUser,
        builder: (context, snapshot) {
          final user = snapshot.data;
          final name = user?.displayName?.trim() ?? '';

          return PageList(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _ProfileCard(
                name: name,
                email: user?.email ?? '',
                verified: user?.emailVerified ?? false,
              ),
              _SectionTitle(t.appearance),
              const DividedCard(
                indent: 56,
                children: [_ThemeTile(), _LanguageTile()],
              ),
              _SectionTitle(t.sectionReminders),
              const DividedCard(children: [ReminderTile()]),
              _SectionTitle(t.sectionData),
              const DividedCard(children: [ExportTile()]),
              _SectionTitle(t.sectionInfo),
              DividedCard(
                indent: 56,
                children: [
                  const FeedbackTile(),
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: Text(t.privacyPolicy),
                    trailing: const Icon(Icons.open_in_new_rounded),
                    onTap: () => openLink(context, AppLinks.privacyPolicy),
                  ),
                  ListTile(
                    leading: const Icon(Icons.mail_outline_rounded),
                    title: Text(t.contactSupport),
                    subtitle: const Text(AppLinks.contactEmail),
                  ),
                  ListTile(
                    leading: const Icon(Icons.info_outline_rounded),
                    title: Text(t.appVersionTitle),
                    subtitle: Text(appVersionLabel),
                  ),
                ],
              ),
              _SectionTitle(t.sectionAccount),
              DividedCard(
                indent: 56,
                children: [
                  ListTile(
                    leading: const Icon(Icons.badge_outlined),
                    title: Text(t.changeDisplayName),
                    subtitle: Text(name.isEmpty ? t.noName : name),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => showEditNameDialog(context, name),
                  ),
                  // Tài khoản Google không có mật khẩu trong FinVault.
                  if (authRepository.hasPassword)
                    ListTile(
                      leading: const Icon(Icons.password_rounded),
                      title: Text(t.changePassword),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => showChangePasswordDialog(context),
                    ),
                  ListTile(
                    leading: const Icon(Icons.logout_rounded),
                    title: Text(t.signOut),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _confirmSignOut(context),
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.delete_forever_rounded,
                      color: colors.error,
                    ),
                    title: Text(
                      t.deleteAccount,
                      style: TextStyle(color: colors.error),
                    ),
                    subtitle: Text(t.deleteAccountSubtitle),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => showDeleteAccountDialog(context),
                  ),
                ],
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
                  name.isNotEmpty ? name : t.noName,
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
                        t.emailVerified,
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
      padding: const EdgeInsets.only(left: 4, top: 28, bottom: 10),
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

  static IconData _icon(ThemePreference theme) => switch (theme) {
    ThemePreference.system => Icons.brightness_auto_rounded,
    ThemePreference.light => Icons.light_mode_outlined,
    ThemePreference.dark => Icons.dark_mode_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: themeController,
      builder: (context, current, _) => _ChoiceTile<ThemePreference>(
        icon: _icon(current),
        title: t.themeTileTitle,
        sheetTitle: t.appearance,
        values: ThemePreference.values,
        current: current,
        labelOf: (theme) => theme.label,
        iconOf: _icon,
        onPicked: themeController.set,
      ),
    );
  }
}

/// Chọn ngôn ngữ: theo điện thoại, tiếng Việt hoặc tiếng Anh.
class _LanguageTile extends StatelessWidget {
  const _LanguageTile();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: languageController,
      builder: (context, current, _) => _ChoiceTile<AppLanguage>(
        icon: Icons.translate_rounded,
        title: t.languageTitle,
        sheetTitle: t.languageTitle,
        values: AppLanguage.values,
        current: current,
        labelOf: (language) => language.label,
        iconOf: (language) => language == AppLanguage.system
            ? Icons.phone_android_rounded
            : Icons.translate_rounded,
        onPicked: languageController.set,
      ),
    );
  }
}

/// Dòng cài đặt cho chọn một trong nhiều giá trị: bấm vào thì mở bảng lựa
/// chọn từ đáy màn hình. Dùng chung cho giao diện và ngôn ngữ, nên kiểu giá
/// trị [T] là kiểu bất kỳ.
class _ChoiceTile<T> extends StatelessWidget {
  const _ChoiceTile({
    required this.icon,
    required this.title,
    required this.sheetTitle,
    required this.values,
    required this.current,
    required this.labelOf,
    required this.iconOf,
    required this.onPicked,
  });

  final IconData icon;
  final String title;
  final String sheetTitle;
  final List<T> values;
  final T current;
  final String Function(T value) labelOf;
  final IconData Function(T value) iconOf;

  /// Áp dụng và lưu giá trị mới.
  final Future<void> Function(T value) onPicked;

  Future<void> _choose(BuildContext context) async {
    HapticFeedback.selectionClick();
    final picked = await showModalBottomSheet<T>(
      context: context,
      // Hiện trên cả thanh tab bên dưới.
      useRootNavigator: true,
      builder: (sheetContext) => SafeArea(
        child: RadioGroup<T>(
          groupValue: current,
          onChanged: (value) => Navigator.pop(sheetContext, value),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    sheetTitle,
                    style: Theme.of(sheetContext).textTheme.titleLarge,
                  ),
                ),
              ),
              for (final value in values)
                RadioListTile<T>(
                  value: value,
                  title: Text(labelOf(value)),
                  secondary: Icon(iconOf(value)),
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
    if (picked == null || picked == current) return;
    try {
      await onPicked(picked);
    } on DataFailure catch (e) {
      if (context.mounted) showError(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(labelOf(current)),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => _choose(context),
    );
  }
}
