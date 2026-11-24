import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/navigation/route_guards.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/models/auth_session.dart';
import '../../domain/models/auth_user.dart';

/// Riverpod StateNotifier controlling the active application session and persistent token lifecycle.
class AuthSessionNotifier extends Notifier<AuthSession> {
  @override
  AuthSession build() {
    final tokenStorage = ref.watch(tokenStorageProvider);
    final savedUser = tokenStorage.getAuthUser();
    final savedToken = tokenStorage.getAuthToken();

    if (savedUser != null && savedToken != null && savedToken.isNotEmpty) {
      final session = AuthSession(user: savedUser, isGuest: false);
      RouteGuards.updateSession(session);
      return session;
    }

    return RouteGuards.sessionListenable.value;
  }

  /// Sets an authenticated user session, persists credentials to storage,
  /// updates [ApiClient] Bearer headers, and notifies GoRouter route guards.
  Future<void> signIn(AuthUser user) async {
    final newSession = AuthSession(user: user, isGuest: false);
    state = newSession;
    RouteGuards.updateSession(newSession);

    final tokenStorage = ref.read(tokenStorageProvider);
    if (user.token != null && user.token!.isNotEmpty) {
      ref.read(apiClientProvider).setAuthToken(user.token);
      await tokenStorage.saveAuthData(
        token: user.token!,
        user: user,
      );
    }
  }

  /// Switches to guest browsing mode and clears stored tokens.
  Future<void> continueAsGuest() async {
    const newSession = AuthSession(isGuest: true);
    state = newSession;
    RouteGuards.updateSession(newSession);

    ref.read(apiClientProvider).clearAuthToken();
    final tokenStorage = ref.read(tokenStorageProvider);
    await tokenStorage.clearAuthData();
  }

  /// Ends the active session, purges persisted credentials, and reverts to guest mode.
  Future<void> logout() async {
    const newSession = AuthSession(isGuest: true);
    state = newSession;
    RouteGuards.updateSession(newSession);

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
