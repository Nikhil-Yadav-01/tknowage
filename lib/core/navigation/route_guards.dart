import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/models/auth_session.dart';
import '../../features/auth/domain/models/auth_user.dart';
import '../../features/auth/domain/models/otp_verification_state.dart';
import '../storage/local_storage.dart';
import 'app_routes.dart';

/// Redirection guards for GoRouter enforcing guest vs. authenticated &
/// verification-complete (Mobile OTP + Aadhaar KYC) route access.
class RouteGuards {
  RouteGuards._();

  /// Flag permitting newly registered users to complete Step 5 / launch OTP
  /// right after auto-authentication on Signup Step 4.
  static bool allowAuthenticatedSignupCompletion = false;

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

  /// Updates the active session and triggers GoRouter redirect re-evaluation.
  static void updateSession(AuthSession session) {
    sessionListenable.value = session;
  }

  /// Sets an authenticated session (convenient for testing or post-login).
  static void setAuthenticated([AuthUser? user]) {
    sessionListenable.value =
        AuthSession(user: user ?? defaultUser, isGuest: false);
  }

  /// Sets explicit guest mode (from "Continue as Guest" button or test setup).
  static void setGuest() {
    allowAuthenticatedSignupCompletion = false;
    sessionListenable.value = AuthSession.guest;
  }

  /// Resets the session state for test isolation or logout.
  static void reset() {
    allowAuthenticatedSignupCompletion = false;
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

    // Allow freshly registered users to remain on (or resume) Signup Step 5
    // until they tap "Complete KYC" or "Back to Login".
    if (isAuth &&
        location == AppRoutes.signup &&
        (allowAuthenticatedSignupCompletion ||
            LocalStorage.hasPendingSignupWelcome)) {
      return null;
    }

    // 1. Unauthenticated / Guest access control:
    //    - Onboarding, Login, Signup, OTP are always accessible.
    //    - Guest-browsable catalog routes (/home, /explore, /books/details, /explore/search)
    //      require an active Guest session (`AuthSession.guest`).
    //    - Everything else redirects to /login (preserving ?from= for protected targets).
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

    // 2. Authenticated verification enforcement:
    //    No authenticated user can enter Home until BOTH Mobile OTP and Aadhaar KYC
    //    are verified.
    if (location == AppRoutes.splash) {
      return null;
    }

    if (!user.isPhoneVerified) {
      if (allowAuthenticatedSignupCompletion ||
          LocalStorage.hasPendingSignupWelcome) {
        return AppRoutes.signup;
      }
      if (location == AppRoutes.otp) {
        return null;
      }
      final mobile = user.phoneNumber.trim();
      if (mobile.isNotEmpty) {
        return '${AppRoutes.otp}?identifier=${Uri.encodeQueryComponent(mobile)}&flow=${OtpVerificationFlow.postSignupKyc.name}&autoSend=true';
      }
      return AppRoutes.otp;
    }

    if (!user.isKycVerified) {
      if (verificationRoutes.contains(location)) {
        return null;
      }
      return AppRoutes.kycAadhaar;
    }

    // 3. Fully verified user on /login or /signup -> resume ?from= or open Home.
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

    // 4. Otherwise allow navigation.
    return null;
  }
}
