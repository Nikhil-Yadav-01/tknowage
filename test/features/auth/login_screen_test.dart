import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/features/auth/data/repositories/auth_repository_provider.dart';
import 'package:tknowage/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:tknowage/features/auth/presentation/login_screen.dart';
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
  void toHome(BuildContext context, {bool clearStack = true}) {}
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
    required String bookTitle,
    required String author,
    required String dueText,
    String? bookImageUrl,
  }) {}
  @override
  void toSavedAddresses(BuildContext context) {}
  @override
  Future<Map<String, String>?> toConfirmLocation(BuildContext context,
      {String? initialAddress}) async {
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
}) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(repository),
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

    testWidgets('failed login displays error snackbar', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final failingRepo = MockAuthRepository(scenario: MockScenario.forceError);

      await tester.pumpWidget(createTestWidget(repository: failingRepo));
      await tester.pump();

      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(0), 'johndoe');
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

    testWidgets('valid login navigates to OTP screen via AppNavigator',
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

      expect(testNav.otpNavigated, true);
      expect(testNav.otpPhoneNumber, '+91 98XXX XXX01');
    });
  });
}
