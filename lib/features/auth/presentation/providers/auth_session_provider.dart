import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/navigation/route_guards.dart';
import '../../domain/models/auth_session.dart';
import '../../domain/models/auth_user.dart';

/// Riverpod StateNotifier controlling the active application session.
class AuthSessionNotifier extends Notifier<AuthSession> {
  @override
  AuthSession build() {
    // Default to authenticated for existing widget test compatibility,
    // or guest for production unauthenticated browsing.
    return RouteGuards.sessionListenable.value;
  }

  /// Sets an authenticated user session and notifies GoRouter route guards.
  void signIn(AuthUser user) {
    final newSession = AuthSession(user: user, isGuest: false);
    state = newSession;
    RouteGuards.updateSession(newSession);
  }

  /// Switches to guest browsing mode.
  void continueAsGuest() {
    const newSession = AuthSession(isGuest: true);
    state = newSession;
    RouteGuards.updateSession(newSession);
  }

  /// Ends the active session and reverts to guest mode.
  void logout() {
    const newSession = AuthSession(isGuest: true);
    state = newSession;
    RouteGuards.updateSession(newSession);
  }
}

/// Provider exposing the active [AuthSession].
final authSessionProvider =
    NotifierProvider<AuthSessionNotifier, AuthSession>(
  AuthSessionNotifier.new,
);
