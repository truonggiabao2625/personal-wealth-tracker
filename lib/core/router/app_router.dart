import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../../features/assets/screens/assets_screen.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/goals/screens/goals_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../shared/widgets/home_shell.dart';

/// Các trang dành cho người chưa đăng nhập.
const _authPaths = {'/dang-nhap', '/dang-ky', '/quen-mat-khau'};

/// Báo cho router chạy lại `redirect` mỗi khi đăng nhập/đăng xuất.
class _AuthRefresh extends ChangeNotifier {
  _AuthRefresh() {
    _sub = authRepository.authStateChanges().listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

/// Toàn bộ đường dẫn màn hình của app.
final appRouter = GoRouter(
  initialLocation: '/tong-quan',
  refreshListenable: _AuthRefresh(),
  redirect: (context, state) {
    final loggedIn = authRepository.currentUser != null;
    final onAuthPage = _authPaths.contains(state.matchedLocation);

    if (!loggedIn && !onAuthPage) return '/dang-nhap';
    if (loggedIn && onAuthPage) return '/tong-quan';
    return null;
  },
  routes: [
    GoRoute(
      path: '/dang-nhap',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/dang-ky',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/quen-mat-khau',
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          HomeShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/tong-quan',
            builder: (context, state) => const DashboardScreen(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/tai-san',
            builder: (context, state) => const AssetsScreen(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/muc-tieu',
            builder: (context, state) => const GoalsScreen(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/cai-dat',
            builder: (context, state) => const SettingsScreen(),
          ),
        ]),
      ],
    ),
  ],
);
