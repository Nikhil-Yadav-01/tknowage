import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/constants/app_links.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/navigation/route_guards.dart';
import 'package:tknowage/core/utils/external_link_service.dart';
import 'package:tknowage/features/auth/data/repositories/auth_repository_provider.dart';
import 'package:tknowage/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:tknowage/features/auth/domain/models/auth_session.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/auth/domain/models/otp_verification_state.dart';
import 'package:tknowage/features/auth/presentation/login_screen.dart';
import 'package:tknowage/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:tknowage/features/auth/presentation/widgets/forgot_password_sheet.dart';
import 'package:tknowage/features/auth/presentation/widgets/auth_branding.dart';
import 'package:tknowage/features/auth/presentation/widgets/auth_footer.dart';
import 'package:tknowage/features/auth/presentation/widgets/auth_gradient_button.dart';
import 'package:tknowage/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:tknowage/features/auth/presentation/widgets/login_form_card.dart';
import 'package:tknowage/features/explore/presentation/widgets/search_models.dart';
import 'package:tknowage/features/kyc/domain/models/kyc_status_data.dart';
import 'package:tknowage/features/wallet/presentation/widgets/payout_method_tile.dart';

class TestAuthNavigationService extends Fake implements AppNavigationService {
  String? lastPushedPath;
  bool homeNavigated = false;
  bool otpNavigated = false;
  String? otpPhoneNumber;
  bool signupNavigated = false;

  @override
  Future<T?> push<T>(BuildContext context, String path, {Object? extra}) async {
    lastPushedPath = path;
    return null;
  }

  @override
  void go(BuildContext context, String path, {Object? extra}) {
    lastPushedPath = path;
  }

  @override
  void replace(BuildContext context, String path, {Object? extra}) {
    lastPushedPath = path;
  }

  @override
  void pop<T>(BuildContext context, [T? result]) {
    Navigator.of(context).pop(result);
  }

  @override
  void maybePop(BuildContext context) {
    Navigator.of(context).maybePop();
  }

  @override
  bool canPop(BuildContext context) => Navigator.of(context).canPop();

  @override
  void toOtp(BuildContext context, {required String phoneNumber}) {
    otpNavigated = true;
    otpPhoneNumber = phoneNumber;
  }

  @override
  void toOtpVerification(
    BuildContext context, {
    required OtpVerificationQuery query,
  }) {
    otpNavigated = true;
    otpPhoneNumber = query.identifier;
  }

  @override
  void toSignup(BuildContext context) {
    signupNavigated = true;
  }

  @override
  void toSplash(BuildContext context) {}
  @override
  void toOnboarding(BuildContext context, {bool replace = true}) {}
  @override
  void toLogin(BuildContext context, {bool clearStack = true}) {}
  @override
  void toHome(BuildContext context, {bool clearStack = true}) {
    homeNavigated = true;
  }
  @override
  void toExplore(BuildContext context) {}
  @override
  void toMyBooks(BuildContext context) {}
  @override
  void toWallet(BuildContext context) {}
  @override
  void toProfile(BuildContext context) {}
  @override
  void toOfflineBooks(BuildContext context) {}
  @override
  void toAddBook(BuildContext context) {}
  @override
  void toMembershipPlans(BuildContext context) {}
  @override
  void toBookDetails(
    BuildContext context, {
    required int listingId,
    required String bookTitle,
    required String author,
    double? buyPrice,
    double? rentPrice,
    String? coverImageUrl,
    int? listingTypeId,
    String? condition,
    double? securityMoney,
  }) {}
  @override
  void toBookCart(BuildContext context,
      {required String bookTitle,
      required double price,
      bool isRental = false}) {}
  @override
  void toBookCheckout(BuildContext context,
      {required String bookTitle,
      required double total,
      bool isRental = false}) {}
  @override
  void toSearchResults(BuildContext context,
      {required String initialQuery,
      List<SearchBookItem> books = const [],
      List<SearchFilterChipData> activeFilters = const []}) {}
  @override
  void toRentalHistory(BuildContext context) {}
  @override
  void toActiveRentalDetails(
    BuildContext context, {
    required String rentalId,
  }) {}
  @override
  void toPastRentalDetails(
    BuildContext context, {
    required String bookTitle,
    required String imageUrl,
    required String returnedDate,
    required String totalPaid,
  }) {}
  @override
  void toReturnBook(
    BuildContext context, {
    String rentalId = '',
    required String bookTitle,
    required String author,
    required String dueText,
    String? bookImageUrl,
  }) {}
  @override
  void toSavedAddresses(BuildContext context) {}
  @override
  Future<Map<String, String>?> toConfirmLocation(
    BuildContext context, {
    String? initialAddress,
    double? initialLatitude,
    double? initialLongitude,
    bool isPickerMode = false,
  }) async {
    return null;
  }
  @override
  void toKycStatus(BuildContext context) {}
  @override
  void toKycDocument(BuildContext context) {}
  @override
  void toKycAadhaar(BuildContext context) {}
  @override
  void toKycPassport(BuildContext context) {}
  @override
  void toKycSelfie(BuildContext context, {bool replace = false}) {}
  @override
  void toKycVerificationStatus(
    BuildContext context, {
    bool replace = false,
    KycReviewStatus status = KycReviewStatus.underReview,
    String? capturedSelfiePath,
    bool submissionConfirmed = false,
  }) {}
  @override
  void toPayoutMethods(BuildContext context,
      {PayoutMethodItem? initialBank,
      String? initialUpi,
      bool defaultToUpi = false}) {}
  @override
  void toBankDetails(BuildContext context) {}
  @override
  void toBankSetup(BuildContext context) {}
  @override
  void toPaymentVerification(BuildContext context,
      {required String bankName,
      required String accountLast4,
      required String accountHolder,
      required String accountType,
      required String ifsc}) {}
}

Widget createTestWidget({
  required MockAuthRepository repository,
  ExternalLinkService? externalLinkService,
  bool isGuest = false,
}) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(repository),
      if (isGuest)
        authSessionProvider.overrideWith(_TestGuestAuthSessionNotifier.new),
      if (externalLinkService != null)
        externalLinkServiceProvider.overrideWithValue(externalLinkService),
    ],
    child: const MaterialApp(
      home: LoginScreen(),
    ),
  );
}

void main() {
  group('LoginScreen Widget Tests', () {
    late MockAuthRepository mockRepository;
    late TestAuthNavigationService testNav;
    late AppNavigationService previousService;

    setUp(() {
      mockRepository = MockAuthRepository();
      testNav = TestAuthNavigationService();
      previousService = AppNavigator.service;
      AppNavigator.service = testNav;
    });

    tearDown(() {
      AppNavigator.service = previousService;
    });

    testWidgets('renders all initial login screen components properly',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      expect(find.byType(AuthBranding), findsOneWidget);
      expect(find.text('Welcome Back'), findsOneWidget);
      expect(find.byType(LoginFormCard), findsOneWidget);
      expect(find.byType(AuthTextField), findsNWidgets(2));
      expect(find.byType(AuthGradientButton), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
      // Google and Apple OAuth sign-in commented out for later
      // expect(find.text('Continue with Google'), findsOneWidget);
      // expect(find.text('Continue with Apple'), findsOneWidget);
      expect(find.byType(AuthFooter), findsOneWidget);
      expect(find.text('Sign Up'), findsOneWidget);
      expect(find.text('Continue as Guest'), findsOneWidget);
    });

    testWidgets('obscure password button toggles text obscuring',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      final obscureButton = find.byIcon(Icons.visibility_outlined);
      expect(obscureButton, findsOneWidget);

      await tester.tap(obscureButton);
      await tester.pump();

      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    });

    testWidgets('clicking sign up navigates to signup screen via AppNavigator',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      await tester.tap(find.text('Sign Up'));
      await tester.pump();

      expect(testNav.signupNavigated, true);
    });

    testWidgets('invalid emailOrMobile shows inline form validation error',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(0), 'invalid_user');
      await tester.enterText(textFields.at(1), 'somepassword');
      await tester.pump();

      await tester.tap(find.text('Login'));
      await tester.pump();

      expect(find.text('Enter a valid email address'), findsOneWidget);
      expect(testNav.homeNavigated, false);
    });

    testWidgets('failed login displays error snackbar', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final failingRepo = MockAuthRepository(scenario: MockScenario.forceError);

      await tester.pumpWidget(createTestWidget(repository: failingRepo));
      await tester.pump();

      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(0), 'johndoe@example.com');
      await tester.enterText(textFields.at(1), 'wrongpass');
      await tester.pump();

      await tester.tap(find.text('Login'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.text(
          'Invalid credentials. Please verify your username and password.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('valid login signs in and navigates directly to Home via AppNavigator',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(0), 'johndoe@example.com');
      await tester.enterText(textFields.at(1), 'securepassword');
      await tester.pump();

      await tester.tap(find.text('Login'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(testNav.homeNavigated, true);
      expect(testNav.otpNavigated, false);
    });

    testWidgets('tapping Continue as Guest enters explicit guest mode and opens Home',
        (tester) async {
      RouteGuards.reset();
      addTearDown(RouteGuards.reset);

      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      await tester.tap(find.text('Continue as Guest'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(RouteGuards.sessionListenable.value.isGuestSession, true);
      expect(testNav.homeNavigated, true);
    });

    testWidgets('login with unverified mobile routes directly to Home without forced OTP',
        (tester) async {
      RouteGuards.reset();
      addTearDown(RouteGuards.reset);

      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final unverifiedRepo = _UnverifiedPhoneMockAuthRepository();
      await tester.pumpWidget(createTestWidget(repository: unverifiedRepo));
      await tester.pump();

      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(0), 'johndoe@example.com');
      await tester.enterText(textFields.at(1), 'securepassword');
      await tester.pump();

      await tester.tap(find.text('Login'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(testNav.otpNavigated, false);
      expect(testNav.homeNavigated, true);
    });

    testWidgets('ForgotPasswordSheet Resend OTP on Step 2 triggers sendOtp again',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final spyRepo = _SendOtpCountingAuthRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [authRepositoryProvider.overrideWithValue(spyRepo)],
          child: const MaterialApp(
            home: Scaffold(
              body: ForgotPasswordSheet(initialIdentifier: '9876543210'),
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('Send OTP'));
      await tester.pumpAndSettle();
      expect(spyRepo.sendOtpCount, 1);
      expect(find.text('Resend OTP'), findsOneWidget);

      await tester.tap(find.text('Resend OTP'));
      await tester.pumpAndSettle();
      expect(spyRepo.sendOtpCount, 2);
    });

    testWidgets('AuthFooter Terms and Privacy links open official legal URLs',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final spyLinks = _SpyAuthExternalLinkService();
      await tester.pumpWidget(
        createTestWidget(
          repository: mockRepository,
          externalLinkService: spyLinks,
        ),
      );
      await tester.pump();

      final footerRichText = tester.widget<RichText>(
        find.descendant(
          of: find.byType(AuthFooter),
          matching: find.byType(RichText),
        ).last,
      );

      TapGestureRecognizer? findRecognizerFor(InlineSpan span, String text) {
        if (span is TextSpan) {
          if (span.text == text && span.recognizer is TapGestureRecognizer) {
            return span.recognizer as TapGestureRecognizer;
          }
          for (final child in span.children ?? const <InlineSpan>[]) {
            final found = findRecognizerFor(child, text);
            if (found != null) return found;
          }
        }
        return null;
      }

      findRecognizerFor(footerRichText.text, 'Terms of Service')?.onTap?.call();
      findRecognizerFor(footerRichText.text, 'Privacy Policy')?.onTap?.call();
      await tester.pump();

      expect(
        spyLinks.openedUrls,
        [AppLinks.termsUrl, AppLinks.privacyPolicyUrl],
      );
    });

    testWidgets(
      'pressing Back as a guest on root LoginScreen returns to Home instead of exiting',
      (tester) async {
        RouteGuards.setGuest();
        addTearDown(RouteGuards.reset);

        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          createTestWidget(repository: mockRepository, isGuest: true),
        );
        await tester.pump();

        final popScope = tester.widget<PopScope<dynamic>>(
          find.byWidgetPredicate((w) => w is PopScope),
        );
        expect(popScope.canPop, isFalse);

        await tester.binding.handlePopRoute();
        await tester.pump();

        expect(testNav.homeNavigated, isTrue);
      },
    );

    testWidgets(
      'unauthenticated non-guest LoginScreen preserves normal back exit behavior',
      (tester) async {
        RouteGuards.reset();
        addTearDown(RouteGuards.reset);

        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(createTestWidget(repository: mockRepository));
        await tester.pump();

        final popScope = tester.widget<PopScope<dynamic>>(
          find.byWidgetPredicate((w) => w is PopScope),
        );
        expect(popScope.canPop, isTrue);
      },
    );
  });
}

class _TestGuestAuthSessionNotifier extends AuthSessionNotifier {
  @override
  AuthSession build() => AuthSession.guest;
}

class _SpyAuthExternalLinkService implements ExternalLinkService {
  final List<String> openedUrls = <String>[];

  @override
  Future<bool> callHelpline() async => true;

  @override
  Future<bool> emailSupport({String? subject}) async => true;

  @override
  Future<bool> openUrl(String url) async {
    openedUrls.add(url);
    return true;
  }
}

class _SendOtpCountingAuthRepository extends MockAuthRepository {
  int sendOtpCount = 0;

  @override
  Future<bool> sendOtp({required String phoneNumber}) async {
    sendOtpCount++;
    return true;
  }
}

class _UnverifiedPhoneMockAuthRepository extends MockAuthRepository {
  @override
  Future<AuthUser> loginWithUsernameOrEmail({
    required String usernameOrEmail,
    required String password,
  }) async {
    return MockAuthRepository.defaultUser.copyWith(
      isPhoneVerified: false,
      isKycVerified: false,
    );
  }
}
