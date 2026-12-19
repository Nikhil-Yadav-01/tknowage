import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/features/auth/data/repositories/auth_repository_provider.dart';
import 'package:tknowage/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:tknowage/features/auth/domain/models/otp_verification_state.dart';
import 'package:tknowage/features/auth/presentation/otp_verification_screen.dart';
import 'package:tknowage/features/auth/presentation/widgets/otp_heading_section.dart';
import 'package:tknowage/features/auth/presentation/widgets/otp_security_illustration.dart';
import 'package:tknowage/features/auth/presentation/widgets/otp_verification_card.dart';
import 'package:tknowage/features/explore/presentation/widgets/search_models.dart';
import 'package:tknowage/features/kyc/domain/models/kyc_status_data.dart';
import 'package:tknowage/features/wallet/presentation/widgets/payout_method_tile.dart';

class TestOtpNavigationService extends Fake implements AppNavigationService {
  String? lastPushedPath;
  bool homeNavigated = false;
  bool aadhaarNavigated = false;
  bool maybePopCalled = false;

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
    maybePopCalled = true;
  }

  @override
  bool canPop(BuildContext context) => true;

  @override
  void toHome(BuildContext context, {bool clearStack = true}) {
    homeNavigated = true;
  }

  @override
  void toSplash(BuildContext context) {}
  @override
  void toOnboarding(BuildContext context, {bool replace = true}) {}
  @override
  void toLogin(BuildContext context, {bool clearStack = true}) {}
  @override
  void toOtp(BuildContext context, {required String phoneNumber}) {}
  @override
  void toSignup(BuildContext context) {}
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
  void toKycAadhaar(BuildContext context) {
    aadhaarNavigated = true;
  }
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
  String identifier = '9876543210',
  String maskedMobileNumber = '+91 98XXX XXX01',
  OtpVerificationFlow flow = OtpVerificationFlow.postSignupKyc,
  bool autoSendOtpOnInit = false,
  VoidCallback? onBack,
  VoidCallback? onChangeMobileNumber,
  VoidCallback? onVerificationSuccess,
}) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp(
      home: OtpVerificationScreen(
        identifier: identifier,
        maskedMobileNumber: maskedMobileNumber,
        flow: flow,
        autoSendOtpOnInit: autoSendOtpOnInit,
        onBack: onBack,
        onChangeMobileNumber: onChangeMobileNumber,
        onVerificationSuccess: onVerificationSuccess,
      ),
    ),
  );
}

void main() {
  group('OtpVerificationScreen Widget Tests', () {
    late MockAuthRepository mockRepository;
    late TestOtpNavigationService testNav;
    late AppNavigationService previousService;

    setUp(() {
      mockRepository = MockAuthRepository();
      testNav = TestOtpNavigationService();
      previousService = AppNavigator.service;
      AppNavigator.service = testNav;
    });

    tearDown(() {
      AppNavigator.service = previousService;
    });

    testWidgets('renders all initial OTP verification screen components properly',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      expect(find.byType(OtpHeadingSection), findsOneWidget);
      expect(find.text('Verify Identity'), findsOneWidget);
      expect(find.textContaining('+91 98XXX XXX01'), findsWidgets);
      expect(find.byType(OtpVerificationCard), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(6));
      expect(find.text('Verify'), findsOneWidget);
      expect(find.byType(OtpSecurityIllustration), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
    });

    testWidgets('tapping back button calls maybePop when no custom callback provided',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pump();

      expect(testNav.maybePopCalled, true);
    });

    testWidgets('custom onBack and onChangeMobileNumber callbacks are invoked',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      bool backCalled = false;
      bool changeMobileCalled = false;

      await tester.pumpWidget(createTestWidget(
        repository: mockRepository,
        onBack: () => backCalled = true,
        onChangeMobileNumber: () => changeMobileCalled = true,
      ));
      await tester.pump();

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pump();
      expect(backCalled, true);

      await tester.tap(find.text('Change mobile number'));
      await tester.pump();
      expect(changeMobileCalled, true);
    });

    testWidgets('entering invalid OTP displays error snackbar', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      final fields = find.byType(TextField);
      for (int i = 0; i < 6; i++) {
        await tester.enterText(fields.at(i), '0');
      }
      await tester.pump();

      await tester.tap(find.text('Verify'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.text('Invalid OTP code. Please try again.'),
        findsOneWidget,
      );
    });

    testWidgets('shows missing mobile notice when identifier is empty',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(
        repository: mockRepository,
        identifier: '',
        maskedMobileNumber: '',
      ));
      await tester.pump();

      expect(find.text('Mobile number not found'), findsOneWidget);
      expect(find.text('Enter Mobile Number'), findsOneWidget);
    });

    testWidgets('entering valid OTP 123456 on postSignupKyc flow navigates to Aadhaar KYC',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      final fields = find.byType(TextField);
      for (int i = 0; i < 6; i++) {
        await tester.enterText(fields.at(i), '${i + 1}');
      }
      await tester.pump();

      await tester.tap(find.text('Verify'));
      await tester.pump();
      // Wait for delayed verification future (1500ms)
      await tester.pump(const Duration(milliseconds: 1600));

      expect(testNav.aadhaarNavigated, true);
    });

    testWidgets('entering valid OTP 123456 on general flow navigates to home',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(
        repository: mockRepository,
        flow: OtpVerificationFlow.general,
      ));
      await tester.pump();

      final fields = find.byType(TextField);
      for (int i = 0; i < 6; i++) {
        await tester.enterText(fields.at(i), '${i + 1}');
      }
      await tester.pump();

      await tester.tap(find.text('Verify'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1600));

      expect(testNav.homeNavigated, true);
    });

    testWidgets('failed autoSendOtpOnInit immediately unlocks Resend Now',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createTestWidget(
          repository: _FailingSendOtpRepository(),
          autoSendOtpOnInit: true,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.textContaining('Resend Now'), findsOneWidget);
    });
  });
}

class _FailingSendOtpRepository extends MockAuthRepository {
  @override
  Future<bool> sendOtp({required String phoneNumber}) async {
    throw const ServerFailure('Rate limit exceeded');
  }
}
