import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/asset.dart';
import '../../data/models/asset_transaction.dart';
import '../../data/models/goal.dart';
import '../../features/assets/screens/asset_detail_screen.dart';
import '../../features/assets/screens/asset_form_screen.dart';
import '../../features/assets/screens/assets_screen.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/goals/screens/goal_form_screen.dart';
import '../../features/goals/screens/goals_screen.dart';
import '../../features/market/screens/market_screen.dart';
import '../../features/reports/screens/compound_calculator_screen.dart';
import '../../features/reports/screens/reports_screen.dart';
import '../../features/reports/screens/target_allocation_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/transactions/screens/transaction_form_screen.dart';
import '../../features/transactions/screens/transactions_screen.dart';
import '../../shared/widgets/animated_branch_container.dart';
import '../../shared/widgets/home_shell.dart';

/// Navigator gốc: các màn con (form, lịch sử) mở toàn màn hình,
/// che thanh tab bên dưới.
final _rootKey = GlobalKey<NavigatorState>();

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
  navigatorKey: _rootKey,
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
      // Giá vàng & tỷ giá: mở được từ Báo cáo và Tài sản.
      path: '/thi-truong',
      builder: (context, state) => const MarketScreen(),
    ),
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
    StatefulShellRoute(
      builder: (context, state, navigationShell) =>
          HomeShell(navigationShell: navigationShell),
      navigatorContainerBuilder: (context, navigationShell, children) =>
          AnimatedBranchContainer(
            currentIndex: navigationShell.currentIndex,
            children: children,
          ),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/tong-quan',
              builder: (context, state) => const DashboardScreen(),
              routes: [
                GoRoute(
                  path: 'giao-dich',
                  parentNavigatorKey: _rootKey,
                  builder: (context, state) => const TransactionsScreen(),
                  routes: [
                    GoRoute(
                      path: 'them',
                      parentNavigatorKey: _rootKey,
                      // Có thể chọn sẵn tài sản và loại:
                      // ?taiSan=<id>&loai=deposit|withdraw
                      builder: (context, state) {
                        final query = state.uri.queryParameters;
                        return TransactionFormScreen(
                          initialAssetId: query['taiSan'],
                          initialType: query['loai'] == 'withdraw'
                              ? TransactionType.withdraw
                              : TransactionType.deposit,
                        );
                      },
                    ),
                    GoRoute(
                      // Giao dịch cần sửa truyền qua `extra`.
                      path: 'sua',
                      parentNavigatorKey: _rootKey,
                      builder: (context, state) => TransactionFormScreen(
                        item: state.extra as AssetTransaction?,
                      ),
                    ),
                  ],
                ),
                GoRoute(
                  path: 'bao-cao',
                  parentNavigatorKey: _rootKey,
                  builder: (context, state) => const ReportsScreen(),
                  routes: [
                    GoRoute(
                      // Tổng tài sản hiện tại (int) truyền qua `extra`.
                      path: 'lai-kep',
                      parentNavigatorKey: _rootKey,
                      builder: (context, state) => CompoundCalculatorScreen(
                        initialAmount: state.extra as int? ?? 0,
                      ),
                    ),
                    GoRoute(
                      // Tỷ trọng đang lưu truyền qua `extra`.
                      path: 'ty-trong',
                      parentNavigatorKey: _rootKey,
                      builder: (context, state) => TargetAllocationScreen(
                        initial:
                            state.extra as Map<AssetType, int>? ?? const {},
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/tai-san',
              builder: (context, state) => const AssetsScreen(),
              routes: [
                GoRoute(
                  path: 'them',
                  parentNavigatorKey: _rootKey,
                  builder: (context, state) => const AssetFormScreen(),
                ),
                GoRoute(
                  // Tài sản cần xem truyền qua `extra`.
                  path: 'chi-tiet',
                  parentNavigatorKey: _rootKey,
                  builder: (context, state) =>
                      AssetDetailScreen(initial: state.extra! as Asset),
                ),
                GoRoute(
                  // Tài sản cần sửa truyền qua `extra`.
                  path: 'sua',
                  parentNavigatorKey: _rootKey,
                  builder: (context, state) =>
                      AssetFormScreen(asset: state.extra as Asset?),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/muc-tieu',
              builder: (context, state) => const GoalsScreen(),
              routes: [
                GoRoute(
                  path: 'them',
                  parentNavigatorKey: _rootKey,
                  builder: (context, state) => const GoalFormScreen(),
                ),
                GoRoute(
                  // Mục tiêu cần sửa truyền qua `extra`.
                  path: 'sua',
                  parentNavigatorKey: _rootKey,
                  builder: (context, state) =>
                      GoalFormScreen(goal: state.extra as Goal?),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/cai-dat',
              builder: (context, state) => const SettingsScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
