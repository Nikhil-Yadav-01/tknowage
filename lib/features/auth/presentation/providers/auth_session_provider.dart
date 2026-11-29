import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/navigation/route_guards.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/auth_flow_stage.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/models/auth_session.dart';
import '../../domain/models/auth_user.dart';

/// Riverpod Notifier controlling the active application session and encrypted
/// single-user token/stage lifecycle.
class AuthSessionNotifier extends Notifier<AuthSession> {
  @override
  AuthSession build() {
    final tokenStorage = ref.watch(tokenStorageProvider);
    final savedUser = tokenStorage.getAuthUser();
    final savedToken = tokenStorage.getAuthToken();

    if (savedUser != null && savedToken != null && savedToken.isNotEmpty) {
      final stage = tokenStorage.resolveResumableStage(savedUser);
      final hydratedUser = savedUser.copyWith(
        isPhoneVerified: savedUser.isPhoneVerified || stage.isPhoneOtpVerified,
        isKycVerified: savedUser.isKycVerified || stage.isBankDetailsSubmitted,
      );
      final session = AuthSession(user: hydratedUser, isGuest: false);
      RouteGuards.updateSession(session, stage: stage);
      return session;
    }

    if (tokenStorage.isGuest &&
        !RouteGuards.sessionListenable.value.isAuthenticated) {
      return AuthSession.guest;
    }

    return RouteGuards.sessionListenable.value;
  }

  /// Sets an authenticated user session, clears any previous user's KYC draft
  /// on account switch, persists JWT + active [AuthFlowStage], and notifies GoRouter.
  Future<void> signIn(
    AuthUser user, {
    AuthFlowStage? initialStage,
  }) async {
    final tokenStorage = ref.read(tokenStorageProvider);
    final prevUser = state.user;
    if (prevUser != null && prevUser.id != user.id) {
      await tokenStorage.clearKycDraft();
    }

    final targetStage = initialStage ??
        (LocalStorage.hasPendingSignupWelcome && !user.isPhoneVerified
            ? AuthFlowStage.authenticatedPendingWelcome
            : tokenStorage.resolveResumableStage(user));

    final normalizedUser = user.copyWith(
      isPhoneVerified: user.isPhoneVerified || targetStage.isPhoneOtpVerified,
      isKycVerified: user.isKycVerified || targetStage.isBankDetailsSubmitted,
    );

    final newSession = AuthSession(user: normalizedUser, isGuest: false);
    state = newSession;
    await LocalStorage.markOnboardingCompleted();
    if (targetStage.isPhoneOtpVerified) {
      RouteGuards.allowAuthenticatedSignupCompletion = false;
      await LocalStorage.setPendingSignupWelcome(false);
    }

    if (normalizedUser.token != null && normalizedUser.token!.isNotEmpty) {
      ref.read(apiClientProvider).setAuthToken(normalizedUser.token);
      await tokenStorage.saveAuthData(
        token: normalizedUser.token!,
        user: normalizedUser,
      );
    }
    await tokenStorage.setFlowStage(user: normalizedUser, stage: targetStage);
    RouteGuards.updateSession(newSession, stage: targetStage);
  }

  /// Advances or resets the active single user's [AuthFlowStage] and keeps
  /// `isPhoneVerified`, `isKycVerified`, encrypted storage, and `RouteGuards` aligned.
  Future<void> advanceFlowStage(
    AuthFlowStage stage, {
    AuthUser? updatedUser,
  }) async {
    final baseUser = updatedUser ?? state.user;
    if (baseUser == null) return;

    final preserved = (baseUser.token?.isNotEmpty == true)
        ? baseUser
        : baseUser.copyWith(token: state.user?.token);

    final syncedUser = preserved.copyWith(
      isPhoneVerified: stage.isPhoneOtpVerified,
      isKycVerified: stage.isBankDetailsSubmitted,
    );

    if (stage != AuthFlowStage.authenticatedPendingWelcome) {
      RouteGuards.allowAuthenticatedSignupCompletion = false;
      await LocalStorage.setPendingSignupWelcome(false);
    }

    final newSession = AuthSession(user: syncedUser, isGuest: false);
    state = newSession;

    final tokenStorage = ref.read(tokenStorageProvider);
    await tokenStorage.updateAuthUser(syncedUser);
    await tokenStorage.setFlowStage(user: syncedUser, stage: stage);
    RouteGuards.updateSession(newSession, stage: stage);
  }

  /// Updates user metadata (e.g., modified mobile number or OTP verified status)
  /// inside the active authenticated session and encrypted storage.
  Future<void> updateUser(
    AuthUser updatedUser, {
    AuthFlowStage? stage,
  }) async {
    final tokenStorage = ref.read(tokenStorageProvider);
    final preserved = updatedUser.token?.isNotEmpty == true
        ? updatedUser
        : updatedUser.copyWith(token: state.user?.token);
    final resolvedStage = stage ??
        (preserved.isPhoneVerified && preserved.isKycVerified
            ? AuthFlowStage.fullyAuthorized
            : preserved.isPhoneVerified
                ? (tokenStorage.getFlowStageForUser(preserved).isPhoneOtpVerified
                    ? tokenStorage.getFlowStageForUser(preserved)
                    : AuthFlowStage.phoneOtpVerified)
                : AuthFlowStage.authenticated);

    if (preserved.isPhoneVerified) {
      RouteGuards.allowAuthenticatedSignupCompletion = false;
      await LocalStorage.setPendingSignupWelcome(false);
    }

    final newSession = AuthSession(user: preserved, isGuest: false);
    state = newSession;

    await tokenStorage.updateAuthUser(preserved);
    await tokenStorage.setFlowStage(user: preserved, stage: resolvedStage);
    RouteGuards.updateSession(newSession, stage: resolvedStage);
  }

  /// Switches to guest browsing mode (only via "Continue as Guest" on Login)
  /// and wipes any prior user's tokens, stage, and KYC draft.
  Future<void> continueAsGuest() async {
    RouteGuards.allowAuthenticatedSignupCompletion = false;
    await LocalStorage.setPendingSignupWelcome(false);
    state = AuthSession.guest;
    RouteGuards.setGuest();

    ref.read(apiClientProvider).clearAuthToken();
    final tokenStorage = ref.read(tokenStorageProvider);
    await tokenStorage.clearAuthData();
    await tokenStorage.setGuest(true);
    await LocalStorage.markOnboardingCompleted();
  }

  /// Ends the active session, purges all single-user credentials, stage, and
  /// KYC draft, and redirects until logging back in or choosing Guest.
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
