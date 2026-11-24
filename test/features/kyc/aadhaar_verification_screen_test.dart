import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/features/explore/presentation/widgets/search_models.dart';
import 'package:tknowage/features/kyc/data/repositories/kyc_repository_provider.dart';
import 'package:tknowage/features/kyc/data/repositories/mock_kyc_repository.dart';
import 'package:tknowage/features/kyc/domain/models/kyc_status_data.dart';
import 'package:tknowage/features/kyc/presentation/aadhaar_verification_screen.dart';
import 'package:tknowage/features/kyc/presentation/widgets/aadhaar_number_card.dart';
import 'package:tknowage/features/kyc/presentation/widgets/aadhaar_otp_card.dart';
import 'package:tknowage/features/kyc/presentation/widgets/aadhaar_scan_section.dart';
import 'package:tknowage/features/wallet/presentation/widgets/payout_method_tile.dart';

class TestKycNavigationService extends Fake implements AppNavigationService {
  String? lastPushedPath;
  bool selfieNavigated = false;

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
  void toKycSelfie(BuildContext context, {bool replace = false}) {
    selfieNavigated = true;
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
  void toKycVerificationStatus(BuildContext context,
      {bool replace = false,
      KycReviewStatus status = KycReviewStatus.underReview,
      String? capturedSelfiePath,
      bool submissionConfirmed = false}) {}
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
  required MockKycRepository repository,
}) {
  return ProviderScope(
    overrides: [
      kycRepositoryProvider.overrideWithValue(repository),
    ],
    child: const MaterialApp(
      home: AadhaarVerificationScreen(),
    ),
  );
}

void main() {
  group('AadhaarVerificationScreen Widget Tests', () {
    late MockKycRepository mockRepository;
    late TestKycNavigationService testNav;
    late AppNavigationService previousService;

    setUp(() {
      mockRepository = MockKycRepository();
      testNav = TestKycNavigationService();
      previousService = AppNavigator.service;
      AppNavigator.service = testNav;
    });

    tearDown(() {
      AppNavigator.service = previousService;
    });

    testWidgets('renders all initial UI components properly',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      expect(find.text('Aadhaar Verification'), findsOneWidget);
      expect(
        find.text('Verify your identity using UIDAI secure gateway.'),
        findsOneWidget,
      );
      expect(find.byType(AadhaarNumberCard), findsOneWidget);
      expect(find.text('Get OTP'), findsOneWidget);
      expect(find.byType(AadhaarScanSection), findsOneWidget);
      expect(find.text('Physical Card Scan'), findsOneWidget);
      expect(find.text('Verify & Continue'), findsOneWidget);

      // OTP card is not shown initially
      expect(find.byType(AadhaarOtpCard), findsNothing);
    });

    testWidgets('entering invalid Aadhaar and clicking Get OTP shows error',
        (tester) async {
      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      final aadhaarInput = find.descendant(
        of: find.byType(AadhaarNumberCard),
        matching: find.byType(TextField),
      );
      await tester.enterText(aadhaarInput, '1234');
      await tester.pump();

      await tester.tap(find.text('Get OTP'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.text('Enter a valid 12-digit Aadhaar number'),
        findsOneWidget,
      );
      expect(find.byType(AadhaarOtpCard), findsNothing);
    });

    testWidgets('entering valid 12 digits and clicking Get OTP reveals OTP card',
        (tester) async {
      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      final aadhaarInput = find.descendant(
        of: find.byType(AadhaarNumberCard),
        matching: find.byType(TextField),
      );
      await tester.enterText(aadhaarInput, '123456789012');
      await tester.pump();

      await tester.tap(find.text('Get OTP'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.text('OTP sent to your UIDAI registered mobile number'),
        findsOneWidget,
      );
      expect(find.byType(AadhaarOtpCard), findsOneWidget);
    });

    testWidgets('obscure button toggles text obscuring', (tester) async {
      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      final obscureButton = find.descendant(
        of: find.byType(AadhaarNumberCard),
        matching: find.byType(IconButton),
      );
      expect(obscureButton, findsOneWidget);

      await tester.tap(obscureButton);
      await tester.pump();

      // Tap again to toggle back
      await tester.tap(obscureButton);
      await tester.pump();
    });

    testWidgets('physical card scan dialog simulates capture for front and back',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      // Tap front scan
      await tester.tap(find.text('Scan Front Side'));
      await tester.pumpAndSettle();

      expect(find.text('Scanning Front...'), findsOneWidget);
      expect(find.text('Simulate Capture'), findsOneWidget);

      await tester.tap(find.text('Simulate Capture'));
      await tester.pumpAndSettle();

      expect(find.text('Front Preview (Demo)'), findsOneWidget);

      // Tap back scan
      await tester.tap(find.text('Scan Back Side'));
      await tester.pumpAndSettle();

      expect(find.text('Scanning Back...'), findsOneWidget);

      await tester.tap(find.text('Simulate Capture'));
      await tester.pumpAndSettle();

      expect(find.text('Back Preview (Demo)'), findsOneWidget);
    });

    testWidgets('clicking verify without fulfilling prerequisites shows error',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      await tester.tap(find.text('Verify & Continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.text('Enter your 12-digit Aadhaar number'),
        findsOneWidget,
      );
    });

    testWidgets(
        'complete valid flow with OTP, card scans, and consent navigates to selfie screen',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      // 1. Enter Aadhaar
      final aadhaarInput = find.descendant(
        of: find.byType(AadhaarNumberCard),
        matching: find.byType(TextField),
      );
      await tester.enterText(aadhaarInput, '123456789012');
      await tester.pump();

      // 2. Request OTP
      await tester.tap(find.text('Get OTP'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(AadhaarOtpCard), findsOneWidget);

      // 3. Fill OTP inputs (6 individual text fields)
      final otpFields = find.descendant(
        of: find.byType(AadhaarOtpCard),
        matching: find.byType(TextField),
      );
      expect(otpFields, findsNWidgets(6));
      for (int i = 0; i < 6; i++) {
        await tester.enterText(otpFields.at(i), '${i + 1}');
        await tester.pump();
      }

      // 4. Scan front and back
      await tester.tap(find.text('Scan Front Side'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simulate Capture'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Scan Back Side'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simulate Capture'));
      await tester.pumpAndSettle();

      // 5. Check consent
      final checkbox = find.byType(Checkbox);
      await tester.tap(checkbox);
      await tester.pump();

      // 6. Click Verify & Continue
      await tester.tap(find.text('Verify & Continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(testNav.selfieNavigated, true);
    });
  });
}
