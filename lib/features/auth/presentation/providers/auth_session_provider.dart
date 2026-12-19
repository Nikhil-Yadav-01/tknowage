import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/navigation/route_guards.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/notifications/push_notification_service.dart';
import '../../../../core/storage/auth_flow_stage.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../../core/storage/token_storage.dart';
import '../../../notifications/data/repositories/notifications_repository_provider.dart';
import '../../../notifications/presentation/providers/notifications_controller.dart';
import '../../data/repositories/auth_repository_provider.dart';
import '../../domain/models/auth_session.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/models/verification_progress.dart';
import '../../domain/policies/verification_policy.dart';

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
      final progress = VerificationPolicy.effectiveProgress(savedUser).copyWith(
        isPhoneVerified: savedUser.isPhoneVerified || stage.isPhoneOtpVerified,
      );
      final hydratedUser = savedUser.copyWith(
        isPhoneVerified: savedUser.isPhoneVerified || stage.isPhoneOtpVerified,
        isKycVerified:
            progress.serverKycStatus == ServerKycStatus.approved ||
                stage.isFullTransactionAuthorized,
        verificationProgress: savedUser.verificationProgress ?? progress,
      );
      final session = AuthSession(user: hydratedUser, isGuest: false);
      RouteGuards.currentStage = stage;
      if (RouteGuards.sessionListenable.value != session) {
        Future.microtask(() {
          RouteGuards.updateSession(session, stage: stage);
        });
      }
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

    final mergedUser = tokenStorage.applyCachedVerification(user);
    final targetStage = initialStage ??
        VerificationPolicy.resolveFlowStage(
          mergedUser,
          localStage: tokenStorage.getFlowStageForUser(mergedUser),
          allowSignupCompletion: LocalStorage.hasPendingSignupWelcome,
          hasCompletedOnboarding: LocalStorage.hasCompletedOnboarding,
        );

    final effectiveProgress = VerificationPolicy.effectiveProgress(mergedUser);
    final syncedProgress = effectiveProgress.copyWith(
      isPhoneVerified:
          effectiveProgress.isPhoneVerified || targetStage.isPhoneOtpVerified,
      isAadhaarCompleted:
          effectiveProgress.isAadhaarCompleted || targetStage.isAadhaarVerified,
      isBankDetailsAdded: effectiveProgress.isBankDetailsAdded ||
          (targetStage.isFullTransactionAuthorized &&
              !effectiveProgress.isBankDetailsSkipped),
      serverKycStatus: targetStage == AuthFlowStage.fullyAuthorized &&
              effectiveProgress.serverKycStatus == ServerKycStatus.notSubmitted
          ? ServerKycStatus.approved
          : effectiveProgress.serverKycStatus,
    );

    final normalizedUser = mergedUser.copyWith(
      isPhoneVerified:
          mergedUser.isPhoneVerified || targetStage.isPhoneOtpVerified,
      isKycVerified:
          syncedProgress.serverKycStatus == ServerKycStatus.approved ||
              targetStage.isFullTransactionAuthorized,
      verificationProgress:
          mergedUser.verificationProgress != null ? syncedProgress : null,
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
    } else {
      await tokenStorage.updateAuthUser(normalizedUser);
    }
    await tokenStorage.setFlowStage(user: normalizedUser, stage: targetStage);
    RouteGuards.updateSession(newSession, stage: targetStage);
    if (normalizedUser.token != null && normalizedUser.token!.isNotEmpty) {
      unawaited(ref.read(pushNotificationServiceProvider).registerToken());
      unawaited(_syncUnreadNotificationsCount());
    }
  }

  Future<void> _syncUnreadNotificationsCount() async {
    try {
      final count =
          await ref.read(notificationsRepositoryProvider).getUnreadCount();
      ref.read(unreadNotificationsCountProvider.notifier).state = count;
    } catch (_) {}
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

    final baseProgress = preserved.verificationProgress ??
        VerificationPolicy.effectiveProgress(preserved);
    final syncedProgress = baseProgress.copyWith(
      isPhoneVerified: baseProgress.isPhoneVerified || stage.isPhoneOtpVerified,
      isAadhaarCompleted:
          baseProgress.isAadhaarCompleted || stage.isAadhaarVerified,
      isPanCompleted: baseProgress.isPanCompleted ||
          (stage.isPanVerified && !baseProgress.isPanSkipped),
      isBankDetailsAdded: baseProgress.isBankDetailsAdded ||
          (stage.isFullTransactionAuthorized &&
              !baseProgress.isBankDetailsSkipped),
      serverKycStatus: stage == AuthFlowStage.fullyAuthorized &&
              baseProgress.serverKycStatus == ServerKycStatus.notSubmitted
          ? ServerKycStatus.approved
          : (stage == AuthFlowStage.homeLimited &&
                  baseProgress.serverKycStatus == ServerKycStatus.notSubmitted
              ? ServerKycStatus.pending
              : baseProgress.serverKycStatus),
    );

    final syncedUser = preserved.copyWith(
      isPhoneVerified: stage.isPhoneOtpVerified,
      isKycVerified: stage.isFullTransactionAuthorized ||
          (stage == AuthFlowStage.homeLimited &&
              syncedProgress.serverKycStatus == ServerKycStatus.approved &&
              syncedProgress.isBankDetailsAdded),
      verificationProgress: syncedProgress,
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
    final withToken = updatedUser.token?.isNotEmpty == true
        ? updatedUser
        : updatedUser.copyWith(token: state.user?.token);
    final withProgress = (withToken.verificationProgress == null &&
            state.user?.verificationProgress != null)
        ? withToken.copyWith(
            verificationProgress: state.user!.verificationProgress!.copyWith(
              isPhoneVerified: withToken.isPhoneVerified ||
                  state.user!.verificationProgress!.isPhoneVerified,
            ),
          )
        : withToken;

    final resolvedStage = stage ??
        VerificationPolicy.resolveFlowStage(
          withProgress,
          localStage: tokenStorage.getFlowStageForUser(withProgress),
          allowSignupCompletion: RouteGuards.allowAuthenticatedSignupCompletion,
          hasCompletedOnboarding: LocalStorage.hasCompletedOnboarding,
        );

    final progress = VerificationPolicy.effectiveProgress(withProgress);
    final syncedUser = withProgress.copyWith(
      isPhoneVerified:
          withProgress.isPhoneVerified || resolvedStage.isPhoneOtpVerified,
      isKycVerified: progress.serverKycStatus == ServerKycStatus.approved ||
          resolvedStage.isFullTransactionAuthorized,
      verificationProgress: withProgress.verificationProgress,
    );

    if (syncedUser.isPhoneVerified) {
      RouteGuards.allowAuthenticatedSignupCompletion = false;
      await LocalStorage.setPendingSignupWelcome(false);
    }

    final newSession = AuthSession(user: syncedUser, isGuest: false);
    state = newSession;

    await tokenStorage.updateAuthUser(syncedUser);
    await tokenStorage.setFlowStage(user: syncedUser, stage: resolvedStage);
    RouteGuards.updateSession(newSession, stage: resolvedStage);
  }

  /// Re-fetches `GET /api/Auth/Profile` for the active user so Home, Profile,
  /// KYC Status, and transaction gates reflect live server verification changes.
  Future<AuthUser?> refreshProfileFromServer({
    bool clearErrorSilently = true,
  }) async {
    final currentUser = state.user;
    if (currentUser == null) return null;

    final tokenStorage = ref.read(tokenStorageProvider);
    final token = (currentUser.token != null && currentUser.token!.isNotEmpty)
        ? currentUser.token
        : tokenStorage.getAuthToken();
    if (token == null || token.isEmpty) return null;

    ref.read(apiClientProvider).setAuthToken(token);

    try {
      final fetched = await ref.read(authRepositoryProvider).fetchProfile();
      final hydrated = fetched.copyWith(
        id: fetched.id.isNotEmpty ? fetched.id : currentUser.id,
        name: fetched.name.isNotEmpty ? fetched.name : currentUser.name,
        email: fetched.email.isNotEmpty ? fetched.email : currentUser.email,
        phoneNumber: fetched.phoneNumber.isNotEmpty
            ? fetched.phoneNumber
            : currentUser.phoneNumber,
        token: token,
      );
      final merged = tokenStorage.applyCachedVerification(hydrated);
      await updateUser(merged);
      return state.user ?? merged;
    } catch (_) {
      if (clearErrorSilently) {
        return null;
      }
      rethrow;
    }
  }

  /// Switches to guest browsing mode (only via "Continue as Guest" on Login)
  /// and wipes any prior user's tokens, stage, and KYC draft.
  Future<void> continueAsGuest() async {
    RouteGuards.allowAuthenticatedSignupCompletion = false;
    await LocalStorage.setPendingSignupWelcome(false);
    state = AuthSession.guest;
    RouteGuards.setGuest();

    ref.read(apiClientProvider).clearAuthToken();
    ref.read(unreadNotificationsCountProvider.notifier).state = 0;
    final tokenStorage = ref.read(tokenStorageProvider);
    await tokenStorage.clearAuthData();
    await tokenStorage.setGuest(true);
    await LocalStorage.markOnboardingCompleted();
  }

  /// Ends the active session, purges all single-user credentials, stage, and
  /// KYC draft, and redirects until logging back in or choosing Guest.
  Future<void> logout() async {
    try {
      await ref.read(pushNotificationServiceProvider).unregisterToken();
    } catch (_) {}

    state = AuthSession.unauthenticated;
    RouteGuards.reset();
    await LocalStorage.setPendingSignupWelcome(false);

    ref.read(apiClientProvider).clearAuthToken();
    ref.read(unreadNotificationsCountProvider.notifier).state = 0;
    final tokenStorage = ref.read(tokenStorageProvider);
    await tokenStorage.clearAuthData();
  }
}

/// Provider exposing the active [AuthSession].
final authSessionProvider =
    NotifierProvider<AuthSessionNotifier, AuthSession>(
  AuthSessionNotifier.new,
);
