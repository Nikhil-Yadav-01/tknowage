import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/navigation/route_guards.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/models/auth_session.dart';
import '../../domain/models/auth_user.dart';

/// Riverpod Notifier controlling the active application session and encrypted
/// token persistence lifecycle.
class AuthSessionNotifier extends Notifier<AuthSession> {
  @override
  AuthSession build() {
    final tokenStorage = ref.watch(tokenStorageProvider);
    final savedUser = tokenStorage.getAuthUser();
    final savedToken = tokenStorage.getAuthToken();

    if (savedUser != null && savedToken != null && savedToken.isNotEmpty) {
      final hydratedUser = tokenStorage.applyCachedVerification(savedUser);
      final session = AuthSession(user: hydratedUser, isGuest: false);
      RouteGuards.updateSession(session);
      return session;
    }

    if (tokenStorage.isGuest &&
        !RouteGuards.sessionListenable.value.isAuthenticated) {
      return AuthSession.guest;
    }

    return RouteGuards.sessionListenable.value;
  }

  /// Sets an authenticated user session, persists JWT credentials to
  /// encrypted [TokenStorage], injects [ApiClient] Bearer headers, and
  /// notifies GoRouter route guards.
  Future<void> signIn(AuthUser user) async {
    final newSession = AuthSession(user: user, isGuest: false);
    state = newSession;
    RouteGuards.updateSession(newSession);
    await LocalStorage.markOnboardingCompleted();
    if (user.isPhoneVerified) {
      RouteGuards.allowAuthenticatedSignupCompletion = false;
      await LocalStorage.setPendingSignupWelcome(false);
    }

    final tokenStorage = ref.read(tokenStorageProvider);
    if (user.token != null && user.token!.isNotEmpty) {
      ref.read(apiClientProvider).setAuthToken(user.token);
      await tokenStorage.saveAuthData(
        token: user.token!,
        user: user,
      );
    }
  }

  /// Updates user metadata (e.g., modified mobile number or OTP verified status)
  /// inside the active authenticated session and encrypted storage.
  Future<void> updateUser(AuthUser updatedUser) async {
    final preserved = updatedUser.token?.isNotEmpty == true
        ? updatedUser
        : updatedUser.copyWith(token: state.user?.token);
    final newSession = AuthSession(user: preserved, isGuest: false);
    state = newSession;
    RouteGuards.updateSession(newSession);
    if (preserved.isPhoneVerified) {
      RouteGuards.allowAuthenticatedSignupCompletion = false;
      await LocalStorage.setPendingSignupWelcome(false);
    }

    final tokenStorage = ref.read(tokenStorageProvider);
    await tokenStorage.updateAuthUser(preserved);
  }

  /// Switches to guest browsing mode (only via "Continue as Guest" on Login)
  /// and clears encrypted tokens.
  Future<void> continueAsGuest() async {
    RouteGuards.allowAuthenticatedSignupCompletion = false;
    state = AuthSession.guest;
    RouteGuards.setGuest();

    ref.read(apiClientProvider).clearAuthToken();
    final tokenStorage = ref.read(tokenStorageProvider);
    await tokenStorage.clearAuthData();
    await tokenStorage.setGuest(true);
    await LocalStorage.markOnboardingCompleted();
  }

  /// Ends the active session, purges encrypted credentials, and blocks unverified/home
  /// access until logging back in or selecting "Continue as Guest".
  Future<void> logout() async {
    state = AuthSession.unauthenticated;
    RouteGuards.reset();
    await LocalStorage.setPendingSignupWelcome(false);

    ref.read(apiClientProvider).clearAuthToken();
    final tokenStorage = ref.read(tokenStorageProvider);
    await tokenStorage.clearAuthData();
  }
}

/// Provider exposing the active [AuthSession].
final authSessionProvider =
    NotifierProvider<AuthSessionNotifier, AuthSession>(
  AuthSessionNotifier.new,
);
