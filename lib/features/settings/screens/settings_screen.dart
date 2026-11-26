import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../auth/data/auth_repository.dart';

/// TV1 + TV4: hồ sơ, khóa app, thông báo, dark mode, ngôn ngữ, xóa tài khoản.
/// Hiện đã có: thông tin người đăng nhập và Đăng xuất (TV1).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmSignOut(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Đăng xuất?'),
        content: const Text('Bạn sẽ cần đăng nhập lại để dùng ứng dụng.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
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
            children: [
              ListTile(
                leading: CircleAvatar(
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                  ),
                ),
                title: Text(name.isNotEmpty ? name : 'Chưa đặt tên'),
                subtitle: Text(email),
              ),
              const Divider(),
              ListTile(
                leading: Icon(Icons.logout, color: colors.error),
                title: Text('Đăng xuất', style: TextStyle(color: colors.error)),
                onTap: () => _confirmSignOut(context),
              ),
            ],
          );
        },
      ),
    );
  }
}
