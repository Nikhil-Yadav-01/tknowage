import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/app/app.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/navigation/app_router.dart';
import 'package:tknowage/core/navigation/app_routes.dart';
import 'package:tknowage/core/navigation/route_guards.dart';
import 'package:tknowage/core/navigation/service/go_router_navigation_service.dart';
import 'package:tknowage/core/storage/auth_flow_stage.dart';
import 'package:tknowage/core/storage/local_storage.dart';
import 'package:tknowage/core/storage/token_storage.dart';
import 'package:tknowage/features/auth/data/repositories/auth_repository_provider.dart';
import 'package:tknowage/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/auth/domain/models/auth_session.dart';
import 'package:tknowage/features/auth/domain/models/verification_progress.dart';
import 'package:tknowage/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:tknowage/features/auth/presentation/login_screen.dart';
import 'package:tknowage/features/books/data/repositories/cart_repository_provider.dart';
import 'package:tknowage/features/books/data/repositories/mock_cart_repository.dart';
import 'package:tknowage/features/books/data/repositories/mock_my_books_repository.dart';
import 'package:tknowage/features/books/data/repositories/my_books_repository_provider.dart';
import 'package:tknowage/features/books/presentation/add_book_screen.dart';
import 'package:tknowage/features/books/presentation/book_cart_screen.dart';
import 'package:tknowage/features/books/presentation/book_checkout_screen.dart';
import 'package:tknowage/features/books/presentation/my_books_screen.dart';
import 'package:tknowage/features/auth/presentation/otp_verification_screen.dart';
import 'package:tknowage/features/auth/presentation/signup_screen.dart';
import 'package:tknowage/features/home/data/repositories/home_repository_provider.dart';
import 'package:tknowage/features/home/data/repositories/mock_home_repository.dart';
import 'package:tknowage/features/home/presentation/home_screen.dart';
import 'package:tknowage/features/kyc/data/repositories/kyc_repository_provider.dart';
import 'package:tknowage/features/kyc/data/repositories/mock_kyc_repository.dart';
import 'package:tknowage/features/kyc/presentation/aadhaar_verification_screen.dart';
import 'package:tknowage/features/kyc/presentation/kyc_bank_details_screen.dart';
import 'package:tknowage/features/kyc/presentation/kyc_status_screen.dart';
import 'package:tknowage/features/kyc/presentation/pan_verification_screen.dart';
import 'package:tknowage/features/kyc/presentation/verification_status_screen.dart';
import 'package:tknowage/features/onboarding/presentation/onboarding_screen.dart';
import 'package:tknowage/features/profile/data/repositories/membership_repository_provider.dart';
import 'package:tknowage/features/profile/data/repositories/mock_membership_repository.dart';
import 'package:tknowage/features/profile/data/repositories/mock_profile_repository.dart';
import 'package:tknowage/features/profile/data/repositories/profile_repository_provider.dart';
import 'package:tknowage/features/profile/presentation/membership_plans_screen.dart';
import 'package:tknowage/features/profile/presentation/profile_screen.dart';
import 'package:tknowage/features/splash/presentation/splash_screen.dart';

void main() {
  setUp(() {
    TokenStorage.reset();
    LocalStorage.reset();
    RouteGuards.reset();
    AppNavigator.service = GoRouterNavigationService();
  });

  tearDown(() {
    RouteGuards.reset();
    LocalStorage.reset();
    TokenStorage.reset();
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
          profileRepositoryProvider.overrideWithValue(MockProfileRepository()),
          membershipRepositoryProvider.overrideWithValue(
            MockMembershipRepository(),
          ),
          kycRepositoryProvider.overrideWithValue(MockKycRepository()),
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
          profileRepositoryProvider.overrideWithValue(MockProfileRepository()),
          membershipRepositoryProvider.overrideWithValue(
            MockMembershipRepository(),
          ),
          kycRepositoryProvider.overrideWithValue(MockKycRepository()),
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
          profileRepositoryProvider.overrideWithValue(MockProfileRepository()),
          membershipRepositoryProvider.overrideWithValue(
            MockMembershipRepository(),
          ),
          kycRepositoryProvider.overrideWithValue(MockKycRepository()),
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

  testWidgets(
      'Cold restart resuming at Bank Details replaces Splash and steps back to PAN -> Aadhaar (never Splash)',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    RouteGuards.setAuthenticated(
      const AuthUser(
        id: 'u_resume',
        name: 'Resume User',
        email: 'resume@example.com',
        phoneNumber: '9876543210',
        token: 'jwt_resume',
        isPhoneVerified: true,
        isKycVerified: false,
      ),
      AuthFlowStage.panVerified,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(MockAuthRepository()),
          profileRepositoryProvider.overrideWithValue(MockProfileRepository()),
          membershipRepositoryProvider.overrideWithValue(
            MockMembershipRepository(),
          ),
          kycRepositoryProvider.overrideWithValue(MockKycRepository()),
        ],
        child: const T9AApp(),
      ),
    );
    await tester.pump();

    AppRouter.router.go(AppRoutes.splash);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(SplashScreen), findsOneWidget);

    // Wait for Splash 4s timer -> lands on KycBankDetailsScreen replacing Splash
    await tester.pump(const Duration(seconds: 4));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(KycBankDetailsScreen), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);

    // Back from Bank Details must open PAN Verification, never SplashScreen
    await tester.tap(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byIcon(Icons.arrow_back_rounded),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(PanVerificationScreen), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);

    // Back from PAN must open Aadhaar Verification, never SplashScreen
    await tester.tap(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byIcon(Icons.arrow_back_rounded),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(AadhaarVerificationScreen), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
  });

  testWidgets(
      'Splash -> Onboarding removes SplashScreen from tree cleanly',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(MockAuthRepository()),
          profileRepositoryProvider.overrideWithValue(MockProfileRepository()),
          membershipRepositoryProvider.overrideWithValue(
            MockMembershipRepository(),
          ),
          kycRepositoryProvider.overrideWithValue(MockKycRepository()),
        ],
        child: const T9AApp(),
      ),
    );
    await tester.pump();

    AppRouter.router.go(AppRoutes.splash);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
  });

  testWidgets(
      'Mandatory OTP from Splash removes Splash, prevents login redirect loop, and OTP -> Aadhaar clears OTP',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    RouteGuards.setAuthenticated(
      const AuthUser(
        id: 'u_otp',
        name: 'OTP User',
        email: 'otp@example.com',
        phoneNumber: '9876543210',
        token: 'jwt_otp',
        isPhoneVerified: false,
        isKycVerified: false,
      ),
      AuthFlowStage.authenticated,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(MockAuthRepository()),
          profileRepositoryProvider.overrideWithValue(MockProfileRepository()),
          membershipRepositoryProvider.overrideWithValue(
            MockMembershipRepository(),
          ),
          kycRepositoryProvider.overrideWithValue(MockKycRepository()),
        ],
        child: const T9AApp(),
      ),
    );
    await tester.pump();

    AppRouter.router.go(AppRoutes.splash);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(OtpVerificationScreen), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);

    final otpContext = tester.element(find.byType(OtpVerificationScreen));
    expect(AppNavigator.canPop(otpContext), isFalse);

    // Advance stage to phoneOtpVerified -> navigate to Aadhaar -> OTP removed
    RouteGuards.setAuthenticated(
      const AuthUser(
        id: 'u_otp',
        name: 'OTP User',
        email: 'otp@example.com',
        phoneNumber: '9876543210',
        token: 'jwt_otp',
        isPhoneVerified: true,
        isKycVerified: false,
      ),
      AuthFlowStage.phoneOtpVerified,
    );
    AppNavigator.toKycAadhaar(otpContext);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(AadhaarVerificationScreen), findsOneWidget);
    expect(find.byType(OtpVerificationScreen), findsNothing);
    expect(
      AppNavigator.canPop(tester.element(find.byType(AadhaarVerificationScreen))),
      isFalse,
    );
  });

  testWidgets(
      'Submitting KYC replaces stack with VerificationStatus and Back returns to HomeScreen',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    RouteGuards.setAuthenticated(
      const AuthUser(
        id: 'u_kyc_done',
        name: 'Done User',
        email: 'done@example.com',
        phoneNumber: '9876543210',
        token: 'jwt_done',
        isPhoneVerified: true,
        isKycVerified: false,
      ),
      AuthFlowStage.panVerified,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(MockAuthRepository()),
          homeRepositoryProvider.overrideWithValue(
            MockHomeRepository(latency: Duration.zero),
          ),
          myBooksRepositoryProvider.overrideWithValue(MockMyBooksRepository()),
          cartRepositoryProvider.overrideWithValue(
            MockCartRepository(simulatedDelay: Duration.zero),
          ),
          profileRepositoryProvider.overrideWithValue(
            MockProfileRepository(simulatedDelay: Duration.zero),
          ),
          membershipRepositoryProvider.overrideWithValue(
            MockMembershipRepository(),
          ),
          kycRepositoryProvider.overrideWithValue(MockKycRepository()),
        ],
        child: const T9AApp(),
      ),
    );
    await tester.pump();

    AppRouter.router.go(AppRoutes.kycBankDetails);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(KycBankDetailsScreen), findsOneWidget);

    // Mark fully authorized & submit -> replace stack with VerificationStatus
    RouteGuards.setAuthenticated(
      const AuthUser(
        id: 'u_kyc_done',
        name: 'Done User',
        email: 'done@example.com',
        phoneNumber: '9876543210',
        token: 'jwt_done',
        isPhoneVerified: true,
        isKycVerified: true,
      ),
      AuthFlowStage.fullyAuthorized,
    );
    AppNavigator.toKycVerificationStatus(
      tester.element(find.byType(KycBankDetailsScreen)),
      replace: true,
      status: KycReviewStatus.underReview,
      submissionConfirmed: true,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(VerificationStatusScreen), findsOneWidget);
    expect(find.byType(KycBankDetailsScreen), findsNothing);

    // Tapping AppBar Back must navigate to HomeScreen, never back to PAN/Bank
    await tester.tap(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byIcon(Icons.arrow_back_rounded),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(PanVerificationScreen), findsNothing);
    expect(find.byType(AadhaarVerificationScreen), findsNothing);
  });

  test('RouteGuards.skipNextAutoSendOtp suppresses only the immediate redirect autoSend',
      () {
    const unverifiedUser = AuthUser(
      id: 'u_guard',
      name: 'Guard User',
      email: 'guard@example.com',
      phoneNumber: '9876543210',
      token: 'jwt_guard',
    );

    RouteGuards.skipNextAutoSendOtp = true;
    final firstRedirect = RouteGuards.otpRedirectForUser(unverifiedUser);
    expect(firstRedirect, isNot(contains('autoSend=true')));
    expect(RouteGuards.skipNextAutoSendOtp, isFalse);

    final secondRedirect = RouteGuards.otpRedirectForUser(unverifiedUser);
    expect(secondRedirect, contains('autoSend=true'));
  });

  testWidgets('Pending KYC user (Status: 0) enters Home freely but is blocked from Checkout and Add Book',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const pendingUser = AuthUser(
      id: 'u_pending',
      name: 'Pending Reader',
      email: 'pending@example.com',
      phoneNumber: '9455366424',
      token: 'jwt_pending',
      isPhoneVerified: true,
      isKycVerified: false,
      verificationProgress: VerificationProgress(
        isPhoneVerified: true,
        isAadhaarCompleted: true,
        isBankDetailsAdded: true,
        serverKycStatus: ServerKycStatus.pending,
        kycRemark: 'Un-Approved',
      ),
    );

    RouteGuards.updateSession(
      const AuthSession(user: pendingUser, isGuest: false),
      stage: AuthFlowStage.homeLimited,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(MockAuthRepository()),
          homeRepositoryProvider.overrideWithValue(
            MockHomeRepository(latency: Duration.zero),
          ),
          myBooksRepositoryProvider.overrideWithValue(MockMyBooksRepository()),
          cartRepositoryProvider.overrideWithValue(
            MockCartRepository(simulatedDelay: Duration.zero),
          ),
          profileRepositoryProvider.overrideWithValue(
            MockProfileRepository(simulatedDelay: Duration.zero),
          ),
          membershipRepositoryProvider.overrideWithValue(
            MockMembershipRepository(),
          ),
          kycRepositoryProvider.overrideWithValue(MockKycRepository()),
        ],
        child: const T9AApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Pending user is allowed directly onto /home (NOT forced back to KYC/OTP)
    AppRouter.router.go(AppRoutes.home);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(HomeScreen), findsOneWidget);

    // Membership plans remain accessible
    AppRouter.router.go(AppRoutes.membershipPlans);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(MembershipPlansScreen), findsOneWidget);

    // Direct navigation to /books/checkout is redirected back to /books/cart
    AppRouter.router.go(AppRoutes.bookCheckout);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(BookCheckoutScreen), findsNothing);
    expect(find.byType(BookCartScreen), findsOneWidget);

    // Direct navigation to /books/add-book is redirected back to /books/my-books
    AppRouter.router.go(AppRoutes.addBook);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(AddBookScreen), findsNothing);
    expect(find.byType(MyBooksScreen), findsOneWidget);
  });

  testWidgets('Rejected KYC user enters Home freely and can re-initiate KYC from Profile without trap',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const rejectedUser = AuthUser(
      id: 'u_rejected',
      name: 'Rejected Reader',
      email: 'rejected@example.com',
      phoneNumber: '9876543210',
      token: 'jwt_rejected',
      isPhoneVerified: true,
      isKycVerified: false,
      verificationProgress: VerificationProgress(
        isPhoneVerified: true,
        isAadhaarCompleted: true,
        serverKycStatus: ServerKycStatus.rejected,
        kycRemark: 'Blurry Aadhaar front image',
      ),
    );

    RouteGuards.updateSession(
      const AuthSession(user: rejectedUser, isGuest: false),
      stage: AuthFlowStage.homeLimited,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(MockAuthRepository()),
          homeRepositoryProvider.overrideWithValue(
            MockHomeRepository(latency: Duration.zero),
          ),
          myBooksRepositoryProvider.overrideWithValue(MockMyBooksRepository()),
          cartRepositoryProvider.overrideWithValue(
            MockCartRepository(simulatedDelay: Duration.zero),
          ),
          profileRepositoryProvider.overrideWithValue(
            MockProfileRepository(simulatedDelay: Duration.zero),
          ),
          membershipRepositoryProvider.overrideWithValue(
            MockMembershipRepository(),
          ),
          kycRepositoryProvider.overrideWithValue(MockKycRepository()),
        ],
        child: const T9AApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Rejected user is NOT forced to KYC; Home renders immediately
    AppRouter.router.go(AppRoutes.home);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(HomeScreen), findsOneWidget);

    // Profile -> My KYC Status renders Re-initiate KYC button & remark
    AppRouter.router.go(AppRoutes.profile);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(ProfileScreen), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(ProfileScreen)),
    );
    await container.read(authSessionProvider.notifier).signIn(
          rejectedUser,
          initialStage: AuthFlowStage.homeLimited,
        );
    await tester.pump();

    AppNavigator.toKycStatus(tester.element(find.byType(ProfileScreen)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(KycStatusScreen), findsOneWidget);
    expect(find.textContaining('Re-initiate KYC Verification'), findsOneWidget);

    // Tapping Re-initiate opens AadhaarVerificationScreen
    await tester.ensureVisible(find.text('Re-initiate KYC Verification'));
    await tester.tap(find.text('Re-initiate KYC Verification'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(AadhaarVerificationScreen), findsOneWidget);
  });

  testWidgets('Fresh user can skip optional PAN step on PanVerificationScreen to reach KycBankDetailsScreen',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const aadhaarDoneUser = AuthUser(
      id: 'u_fresh_pan',
      name: 'Fresh Reader',
      email: 'fresh@example.com',
      phoneNumber: '9197573260',
      token: 'jwt_fresh',
      isPhoneVerified: true,
      isKycVerified: false,
      verificationProgress: VerificationProgress(
        isPhoneVerified: true,
        isAadhaarCompleted: true,
        serverKycStatus: ServerKycStatus.notSubmitted,
      ),
    );

    RouteGuards.updateSession(
      const AuthSession(user: aadhaarDoneUser, isGuest: false),
      stage: AuthFlowStage.aadhaarVerified,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(MockAuthRepository()),
          kycRepositoryProvider.overrideWithValue(MockKycRepository()),
        ],
        child: const T9AApp(),
      ),
    );
    await tester.pump();
    AppRouter.router.go(AppRoutes.kycPan);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(PanVerificationScreen), findsOneWidget);
    expect(find.text('Skip PAN for Now'), findsOneWidget);

    await tester.ensureVisible(find.text('Skip PAN for Now'));
    await tester.tap(find.text('Skip PAN for Now'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(KycBankDetailsScreen), findsOneWidget);
    expect(find.text('Skip Bank & Submit Aadhaar'), findsOneWidget);
  });

  testWidgets('Approved user without Bank Details stays homeLimited and is blocked from Checkout & Add Book',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const approvedNoBank = AuthUser(
      id: 'u_no_bank',
      name: 'No Bank User',
      email: 'nobank@example.com',
      phoneNumber: '9876543210',
      token: 'jwt_nobank',
      isPhoneVerified: true,
      isKycVerified: false,
      verificationProgress: VerificationProgress(
        isPhoneVerified: true,
        isAadhaarCompleted: true,
        isPanSkipped: true,
        isBankDetailsAdded: false,
        isBankDetailsSkipped: true,
        serverKycStatus: ServerKycStatus.approved,
      ),
    );

    RouteGuards.updateSession(
      const AuthSession(user: approvedNoBank, isGuest: false),
      stage: AuthFlowStage.homeLimited,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(MockAuthRepository()),
          homeRepositoryProvider.overrideWithValue(
            MockHomeRepository(latency: Duration.zero),
          ),
          myBooksRepositoryProvider.overrideWithValue(MockMyBooksRepository()),
          cartRepositoryProvider.overrideWithValue(
            MockCartRepository(simulatedDelay: Duration.zero),
          ),
          profileRepositoryProvider.overrideWithValue(
            MockProfileRepository(simulatedDelay: Duration.zero),
          ),
          membershipRepositoryProvider.overrideWithValue(
            MockMembershipRepository(),
          ),
          kycRepositoryProvider.overrideWithValue(MockKycRepository()),
        ],
        child: const T9AApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    AppRouter.router.go(AppRoutes.home);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(HomeScreen), findsOneWidget);

    AppRouter.router.go(AppRoutes.bookCheckout);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(BookCheckoutScreen), findsNothing);
    expect(find.byType(BookCartScreen), findsOneWidget);

    AppRouter.router.go(AppRoutes.addBook);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(AddBookScreen), findsNothing);
    expect(find.byType(MyBooksScreen), findsOneWidget);
  });
}
