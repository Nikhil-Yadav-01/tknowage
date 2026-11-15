import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import '../../features/auth/presentation/auth_provider.dart';
import 'app_routes.dart';

/// Redirection guards for GoRouter
class RouteGuards {
  RouteGuards._();

  /// Redirects unauthenticated users to Login page
  // static String? authGuard(BuildContext context, GoRouterState state, AuthProvider authProvider) {
  //   final isAuthenticated = authProvider.isAuthenticated;
  //   final isLoggingIn = state.matchedLocation == AppRoutes.loginPath;
  //
  //   if (!isAuthenticated && !isLoggingIn) {
  //     return AppRoutes.loginPath;
  //   }
  //
  //   if (isAuthenticated && isLoggingIn) {
  //     return AppRoutes.homeTabPath;
  //   }
  //
  //   return null;
  // }
}
