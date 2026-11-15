import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import '../features/auth/presentation/auth_provider.dart';
// import '../features/auth/presentation/login_page.dart';
// import '../features/dashboard/presentation/dashboard_page.dart';
// import '../features/dashboard/presentation/detail_page.dart';
// import '../features/dashboard/presentation/home_tab.dart';
// import '../features/dashboard/presentation/profile_tab.dart';
// import '../features/dashboard/presentation/settings_tab.dart';
import '../shared/presentation/components/error_view.dart';
import 'app_routes.dart';
import 'route_guards.dart';

class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

  // static GoRouter createRouter(AuthProvider authProvider) {
  //   return GoRouter(
  //     navigatorKey: rootNavigatorKey,
  //     initialLocation: AppRoutes.homeTabPath,
  //     refreshListenable: authProvider,
  //     redirect: (context, state) => RouteGuards.authGuard(context, state, authProvider),
  //     errorBuilder: (context, state) => Scaffold(
  //       body: ErrorView(
  //         title: 'Route Not Found',
  //         message: 'No path defined for ${state.uri.path}',
  //         onRetry: () => context.go(AppRoutes.homeTabPath),
  //       ),
  //     ),
  //     routes: [
  //       // Auth Route
  //       GoRoute(
  //         path: AppRoutes.loginPath,
  //         name: AppRoutes.loginName,
  //         builder: (context, state) => const LoginPage(),
  //       ),
  //
  //       // Standalone Detail View
  //       GoRoute(
  //         path: AppRoutes.detailPath,
  //         name: AppRoutes.detailName,
  //         builder: (context, state) => const DetailPage(),
  //       ),
  //
  //       // Stateful Nested Shell Route for Dashboard Tabs
  //       StatefulShellRoute.indexedStack(
  //         builder: (context, state, navigationShell) {
  //           return DashboardPage(navigationShell: navigationShell);
  //         },
  //         branches: [
  //           // Branch 1: Home Tab
  //           StatefulShellBranch(
  //             routes: [
  //               GoRoute(
  //                 path: AppRoutes.homeTabPath,
  //                 name: AppRoutes.homeTabName,
  //                 builder: (context, state) => const HomeTab(),
  //               ),
  //             ],
  //           ),
  //           // Branch 2: Profile Tab
  //           StatefulShellBranch(
  //             routes: [
  //               GoRoute(
  //                 path: AppRoutes.profileTabPath,
  //                 name: AppRoutes.profileTabName,
  //                 builder: (context, state) => const ProfileTab(),
  //               ),
  //             ],
  //           ),
  //           // Branch 3: Settings Tab
  //           StatefulShellBranch(
  //             routes: [
  //               GoRoute(
  //                 path: AppRoutes.settingsTabPath,
  //                 name: AppRoutes.settingsTabName,
  //                 builder: (context, state) => const SettingsTab(),
  //               ),
  //             ],
  //           ),
  //         ],
  //       ),
  //     ],
  //   );
  // }
}
