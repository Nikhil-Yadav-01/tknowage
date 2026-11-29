import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/app/app.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/navigation/app_router.dart';
import 'package:tknowage/core/navigation/app_routes.dart';
import 'package:tknowage/core/navigation/route_guards.dart';
import 'package:tknowage/core/storage/auth_flow_stage.dart';
import 'package:tknowage/features/auth/data/repositories/auth_repository_provider.dart';
import 'package:tknowage/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/auth/presentation/login_screen.dart';
import 'package:tknowage/features/auth/presentation/otp_verification_screen.dart';
import 'package:tknowage/features/auth/presentation/signup_screen.dart';
import 'package:tknowage/features/home/presentation/home_screen.dart';
import 'package:tknowage/features/kyc/presentation/aadhaar_verification_screen.dart';
import 'package:tknowage/features/kyc/presentation/kyc_bank_details_screen.dart';
import 'package:tknowage/features/kyc/presentation/kyc_status_screen.dart';
import 'package:tknowage/features/kyc/presentation/pan_verification_screen.dart';
import 'package:tknowage/features/profile/presentation/membership_plans_screen.dart';
import 'package:tknowage/features/profile/presentation/profile_screen.dart';

void main() {
  setUp(() {
    RouteGuards.reset();
    AppNavigator.service = AppNavigator.service;
  });

  tearDown(() {
    RouteGuards.reset();
  });

  testWidgets('Imperative push updates router URL from /login -> /signup and /profile -> /profile/membership & /kyc',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(MockAuthRepository()),
        ],
        child: const T9AApp(),
      ),
    );
    await tester.pump();

    AppRouter.router.go(AppRoutes.login);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(
      AppRouter.router.routeInformationProvider.value.uri.path,
      AppRoutes.login,
    );

    // Push Signup from Login -> URL must reflect /signup (not remain /login)
    final loginContext = tester.element(find.byType(LoginScreen));
    AppNavigator.toSignup(loginContext);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(SignupScreen), findsOneWidget);
    expect(
      AppRouter.router.routeInformationProvider.value.uri.path,
      AppRoutes.signup,
    );

    // Authenticate verified user -> visit Profile and push sub-screens
    RouteGuards.setAuthenticated(
      const AuthUser(
        id: 'u_verified',
        name: 'Verified User',
        email: 'verified@example.com',
        phoneNumber: '9876543210',
        token: 'jwt_verified',
        isPhoneVerified: true,
        isKycVerified: true,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    AppRouter.router.go(AppRoutes.profile);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(
      AppRouter.router.routeInformationProvider.value.uri.path,
      AppRoutes.profile,
    );

    // Push Membership Plans -> URL reflects /profile/membership
    final profileContext = tester.element(find.byType(ProfileScreen));
    AppNavigator.toMembershipPlans(profileContext);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(MembershipPlansScreen), findsOneWidget);
    expect(
      AppRouter.router.routeInformationProvider.value.uri.path,
      AppRoutes.membershipPlans,
    );

    // Pop back -> returns to /profile, push KYC -> URL reflects /kyc
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      AppRouter.router.routeInformationProvider.value.uri.path,
      AppRoutes.profile,
    );

    AppNavigator.toKycStatus(tester.element(find.byType(ProfileScreen)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(KycStatusScreen), findsOneWidget);
    expect(
      AppRouter.router.routeInformationProvider.value.uri.path,
      AppRoutes.kycStatus,
    );
  });

  testWidgets('Unauthenticated user is blocked from /home unless Continue as Guest is selected',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(MockAuthRepository()),
        ],
        child: const T9AApp(),
      ),
    );
    await tester.pump();

    // Try opening /home without logging in or tapping Continue as Guest
    AppRouter.router.go(AppRoutes.home);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(HomeScreen), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);

    // Tap "Continue as Guest" on LoginScreen -> now allowed on Home
    await tester.tap(find.text('Continue as Guest'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('Authenticated user must complete OTP and Aadhaar KYC before reaching /home',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(MockAuthRepository()),
        ],
        child: const T9AApp(),
      ),
    );
    await tester.pump();

    // 1. Freshly registered / unverified user (OTP=false, KYC=false)
    RouteGuards.setAuthenticated(
      const AuthUser(
        id: 'u_new',
        name: 'New User',
        email: 'new@example.com',
        phoneNumber: '9876543210',
        token: 'jwt_new',
        isPhoneVerified: false,
        isKycVerified: false,
      ),
    );
    AppRouter.router.go(AppRoutes.home);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(HomeScreen), findsNothing);
    expect(find.byType(OtpVerificationScreen), findsOneWidget);
    expect(
      AppRouter.router.routeInformationProvider.value.uri.path,
      AppRoutes.otp,
    );

    // 2. Mobile OTP verified, Aadhaar KYC still pending -> must land on Aadhaar, never Home
    RouteGuards.setAuthenticated(
      const AuthUser(
        id: 'u_new',
        name: 'New User',
        email: 'new@example.com',
        phoneNumber: '9876543210',
        token: 'jwt_new',
        isPhoneVerified: true,
        isKycVerified: false,
      ),
    );
    AppRouter.router.go(AppRoutes.home);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(HomeScreen), findsNothing);
    expect(find.byType(AadhaarVerificationScreen), findsOneWidget);
    expect(
      AppRouter.router.routeInformationProvider.value.uri.path,
      AppRoutes.kycAadhaar,
    );

    // 2b. Aadhaar completed -> resumes straight at PAN Verification
    RouteGuards.setAuthenticated(
      const AuthUser(
        id: 'u_new',
        name: 'New User',
        email: 'new@example.com',
        phoneNumber: '9876543210',
        token: 'jwt_new',
        isPhoneVerified: true,
        isKycVerified: false,
      ),
      AuthFlowStage.aadhaarVerified,
    );
    AppRouter.router.go(AppRoutes.home);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(HomeScreen), findsNothing);
    expect(find.byType(PanVerificationScreen), findsOneWidget);
    expect(
      AppRouter.router.routeInformationProvider.value.uri.path,
      AppRoutes.kycPan,
    );

    // 2c. PAN completed -> resumes straight at Bank Details
    RouteGuards.setAuthenticated(
      const AuthUser(
        id: 'u_new',
        name: 'New User',
        email: 'new@example.com',
        phoneNumber: '9876543210',
        token: 'jwt_new',
        isPhoneVerified: true,
        isKycVerified: false,
      ),
      AuthFlowStage.panVerified,
    );
    AppRouter.router.go(AppRoutes.home);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(HomeScreen), findsNothing);
    expect(find.byType(KycBankDetailsScreen), findsOneWidget);
    expect(
      AppRouter.router.routeInformationProvider.value.uri.path,
      AppRoutes.kycBankDetails,
    );

    // 3. Both Mobile OTP and Aadhaar KYC verified -> Home renders
    RouteGuards.setAuthenticated(
      const AuthUser(
        id: 'u_new',
        name: 'New User',
        email: 'new@example.com',
        phoneNumber: '9876543210',
        token: 'jwt_new',
        isPhoneVerified: true,
        isKycVerified: true,
      ),
    );
    AppRouter.router.go(AppRoutes.home);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
