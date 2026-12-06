import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/models/auth_session.dart';
import '../../features/auth/domain/models/auth_user.dart';
import '../../features/auth/domain/models/otp_verification_state.dart';
import '../../features/auth/domain/policies/verification_policy.dart';
import '../../core/utils/app_validators.dart';
import '../storage/auth_flow_stage.dart';
import '../storage/local_storage.dart';
import '../storage/token_storage.dart';
import 'app_routes.dart';

/// Redirection guards for GoRouter enforcing guest vs. authenticated &
/// sequential verification-stage access (`AuthFlowStage`).
class RouteGuards {
  RouteGuards._();

  /// Flag permitting newly registered users to complete Step 5 / launch OTP
  /// right after auto-authentication on Signup Step 4.
  static bool allowAuthenticatedSignupCompletion = false;

  /// One-shot guard preventing duplicate `autoSend=true` on GoRouter redirect
  /// when callers (e.g. Signup Step 5 Complete KYC) just dispatched OTP manually.
  static bool skipNextAutoSendOtp = false;

  /// Current sequential milestone for the active user session.
  static AuthFlowStage currentStage = AuthFlowStage.unauthenticated;

  /// Default test user session for isolated navigation tests.
  static const AuthUser defaultUser = AuthUser(
    id: 'user_default',
    name: 'Aiden Pearce',
    email: 'aiden.pearce@example.com',
    phoneNumber: '9876543210',
    token: 'jwt_mock_token_aiden',
    roleId: 1,
    isEmailVerified: true,
    isPhoneVerified: true,
    isKycVerified: true,
  );

  /// Active user session listenable consumed by GoRouter.refreshListenable.
  static final ValueNotifier<AuthSession> sessionListenable =
      ValueNotifier<AuthSession>(AuthSession.unauthenticated);

  static AuthFlowStage deriveStageFromUser(AuthUser? user) {
    return VerificationPolicy.resolveFlowStage(
      user,
      allowSignupCompletion:
          allowAuthenticatedSignupCompletion || LocalStorage.hasPendingSignupWelcome,
      hasCompletedOnboarding: LocalStorage.hasCompletedOnboarding,
    );
  }

  /// Updates the active session and triggers GoRouter redirect re-evaluation.
  static void updateSession(AuthSession session, {AuthFlowStage? stage}) {
    currentStage = stage ??
        (session.user != null
            ? TokenStorage.instance.getFlowStageForUser(session.user)
            : deriveStageFromUser(null));
    sessionListenable.value = session;
  }

  /// Sets an authenticated session (convenient for testing or post-login).
  static void setAuthenticated([AuthUser? user, AuthFlowStage? stage]) {
    final resolved = user ?? defaultUser;
    currentStage = stage ?? deriveStageFromUser(resolved);
    sessionListenable.value = AuthSession(user: resolved, isGuest: false);
  }

  /// Sets explicit guest mode (from "Continue as Guest" button or test setup).
  static void setGuest() {
    allowAuthenticatedSignupCompletion = false;
    skipNextAutoSendOtp = false;
    currentStage = LocalStorage.hasCompletedOnboarding
        ? AuthFlowStage.unauthenticated
        : AuthFlowStage.onboarding;
    sessionListenable.value = AuthSession.guest;
  }

  /// Resets the session state for test isolation or logout.
  static void reset() {
    allowAuthenticatedSignupCompletion = false;
    skipNextAutoSendOtp = false;
    currentStage = LocalStorage.hasCompletedOnboarding
        ? AuthFlowStage.unauthenticated
        : AuthFlowStage.onboarding;
    sessionListenable.value = AuthSession.unauthenticated;
  }

  /// Onboarding and authentication routes accessible before sign-in.
  static const Set<String> onboardingAuthRoutes = {
    AppRoutes.splash,
    AppRoutes.onboarding,
    AppRoutes.login,
    AppRoutes.otp,
    AppRoutes.signup,
  };

  /// Verification routes allowed while authenticated with pending OTP / Aadhaar KYC.
  static const Set<String> verificationRoutes = {
    AppRoutes.otp,
    AppRoutes.kycStatus,
    AppRoutes.kycDocument,
    AppRoutes.kycAadhaar,
    AppRoutes.kycPan,
    AppRoutes.kycBankDetails,
    AppRoutes.kycVerificationStatus,
  };

  /// Whitelist of browse routes accessible to explicit Guest sessions.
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
    AppRoutes.notifications,
  };

  /// Routes restricted to unauthenticated/guest users (redirects verified users away).
  static const Set<String> authOnlyRoutes = {
    AppRoutes.login,
    AppRoutes.signup,
  };

  static String otpRedirectForUser(AuthUser user) {
    final shouldAutoSend = !skipNextAutoSendOtp;
    skipNextAutoSendOtp = false;
    final mobile = AppValidators.normalizeMobile10Digits(user.phoneNumber.trim());
    final query = <String>[
      if (mobile.isNotEmpty) 'identifier=${Uri.encodeQueryComponent(mobile)}',
      'flow=${OtpVerificationFlow.postSignupKyc.name}',
      if (shouldAutoSend) 'autoSend=true',
    ].join('&');
    return '${AppRoutes.otp}?$query';
  }

  static AuthFlowStage _effectiveAuthStage(AuthUser user) {
    return VerificationPolicy.resolveFlowStage(
      user,
      localStage: currentStage.isAuthenticated ? currentStage : null,
      allowSignupCompletion:
          allowAuthenticatedSignupCompletion || LocalStorage.hasPendingSignupWelcome,
      hasCompletedOnboarding: LocalStorage.hasCompletedOnboarding,
    );
  }

  /// Route redirection callback for GoRouter.
  static String? redirect(BuildContext context, GoRouterState state) {
    final session = sessionListenable.value;
    final String? topPath = state.topRoute?.path;
    final String location =
        (topPath != null && topPath.isNotEmpty && topPath.startsWith('/'))
            ? topPath
            : state.matchedLocation;

    final user = session.user;
    final isAuth = session.isAuthenticated && user != null;

    // 1. Unauthenticated / Guest access control.
    if (!isAuth) {
      if (onboardingAuthRoutes.contains(location)) {
        return null;
      }
      if (session.isGuestSession && publicRoutes.contains(location)) {
        return null;
      }
      if (location == AppRoutes.home) {
        return AppRoutes.login;
      }
      final from = Uri.encodeComponent(location);
      return '${AppRoutes.login}?from=$from';
    }

    if (location == AppRoutes.splash) {
      return null;
    }

    // 2. Sequential stage verification enforcement for all authenticated roles.
    final stage = _effectiveAuthStage(user);
    switch (stage) {
      case AuthFlowStage.onboarding:
      case AuthFlowStage.unauthenticated:
        return AppRoutes.login;

      case AuthFlowStage.authenticatedPendingWelcome:
        return location == AppRoutes.signup ? null : AppRoutes.signup;

      case AuthFlowStage.authenticated:
        return location == AppRoutes.otp ? null : otpRedirectForUser(user);

      case AuthFlowStage.phoneOtpVerified:
        const allowed = {
          AppRoutes.otp,
          AppRoutes.kycStatus,
          AppRoutes.kycDocument,
          AppRoutes.kycAadhaar,
          AppRoutes.kycVerificationStatus,
        };
        if (allowed.contains(location) || verificationRoutes.contains(location)) {
          return location == AppRoutes.kycPan ||
                  location == AppRoutes.kycBankDetails
              ? AppRoutes.kycAadhaar
              : null;
        }
        return AppRoutes.kycAadhaar;

      case AuthFlowStage.aadhaarVerified:
        const allowed = {
          AppRoutes.kycAadhaar,
          AppRoutes.kycPan,
          AppRoutes.kycStatus,
          AppRoutes.kycDocument,
        };
        return allowed.contains(location) ? null : AppRoutes.kycPan;

      case AuthFlowStage.panVerified:
        const allowed = {
          AppRoutes.kycAadhaar,
          AppRoutes.kycPan,
          AppRoutes.kycBankDetails,
          AppRoutes.kycStatus,
          AppRoutes.kycDocument,
        };
        return allowed.contains(location) ? null : AppRoutes.kycBankDetails;

      case AuthFlowStage.homeLimited:
        if (authOnlyRoutes.contains(location)) {
          final fromParam = state.uri.queryParameters['from'];
          if (fromParam != null && fromParam.isNotEmpty) {
            final decodedFrom = Uri.decodeComponent(fromParam);
            if (decodedFrom.startsWith('/') &&
                !authOnlyRoutes.contains(decodedFrom)) {
              if (decodedFrom == AppRoutes.bookCheckout &&
                  !VerificationPolicy.canCheckout(user)) {
                return AppRoutes.bookCart;
              }
              if (decodedFrom == AppRoutes.addBook &&
                  !VerificationPolicy.canListBook(user)) {
                return AppRoutes.myBooks;
              }
              return decodedFrom;
            }
          }
          return AppRoutes.home;
        }
        if (location == AppRoutes.bookCheckout &&
            !VerificationPolicy.canCheckout(user)) {
          return AppRoutes.bookCart;
        }
        if (location == AppRoutes.addBook &&
            !VerificationPolicy.canListBook(user)) {
          return AppRoutes.myBooks;
        }
        return null;

      case AuthFlowStage.fullyAuthorized:
        if (authOnlyRoutes.contains(location)) {
          final fromParam = state.uri.queryParameters['from'];
          if (fromParam != null && fromParam.isNotEmpty) {
            final decodedFrom = Uri.decodeComponent(fromParam);
            if (decodedFrom.startsWith('/') &&
                !authOnlyRoutes.contains(decodedFrom)) {
              return decodedFrom;
            }
          }
          return AppRoutes.home;
        }
        return null;
    }
  }
}
