import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/models/auth_session.dart';
import '../../features/auth/domain/models/auth_user.dart';
import 'app_routes.dart';

/// Redirection guards for GoRouter enforcing guest vs. authenticated route access.
class RouteGuards {
  RouteGuards._();

  /// Default test user session for convenience.
  static const AuthUser defaultUser = AuthUser(
    id: 'user_default',
    name: 'Aiden Pearce',
    email: 'aiden.pearce@example.com',
    phoneNumber: '+91 98765 43210',
    token: 'jwt_mock_token_aiden',
    roleId: 1,
    isEmailVerified: true,
    isPhoneVerified: true,
  );

  /// Active user session listenable consumed by GoRouter.refreshListenable.
  static final ValueNotifier<AuthSession> sessionListenable =
      ValueNotifier<AuthSession>(const AuthSession(isGuest: true));

  /// Updates the active session and triggers GoRouter redirect re-evaluation.
  static void updateSession(AuthSession session) {
    sessionListenable.value = session;
  }

  /// Sets an authenticated session (convenient for testing or post-login).
  static void setAuthenticated([AuthUser? user]) {
    sessionListenable.value =
        AuthSession(user: user ?? defaultUser, isGuest: false);
  }

  /// Sets guest mode (unauthenticated exploration).
  static void setGuest() {
    sessionListenable.value = const AuthSession(isGuest: true);
  }

  /// Resets the session state for test isolation.
  static void reset() {
    sessionListenable.value = const AuthSession(isGuest: true);
  }

  /// Whitelist of routes accessible to anyone (including guests).
  static const Set<String> publicRoutes = {
    AppRoutes.splash,
    AppRoutes.onboarding,
    AppRoutes.login,
    AppRoutes.otp,
    AppRoutes.signup,
    AppRoutes.home,
    AppRoutes.explore,
    AppRoutes.bookDetails,
    AppRoutes.searchResults,
  };

  /// Routes restricted to unauthenticated/guest users (redirects to home if already logged in).
  static const Set<String> authOnlyRoutes = {
    AppRoutes.login,
    AppRoutes.otp,
    AppRoutes.signup,
  };

  /// Route redirection callback for GoRouter.
  static String? redirect(BuildContext context, GoRouterState state) {
    final session = sessionListenable.value;
    final location = state.matchedLocation;

    final isAuth = session.isAuthenticated;
    final isPublic = publicRoutes.contains(location);
    final isAuthRoute = authOnlyRoutes.contains(location);

    // 1. If an already authenticated user navigates to login/signup/otp, redirect them to Home.
    if (isAuth && isAuthRoute) {
      return AppRoutes.home;
    }

    // 2. If a guest or unauthenticated user tries to access a protected route, redirect to Login.
    if (!isAuth && !isPublic) {
      final from = Uri.encodeComponent(location);
      return '${AppRoutes.login}?from=$from';
    }

    // 3. Otherwise allow navigation.
    return null;
  }
}
