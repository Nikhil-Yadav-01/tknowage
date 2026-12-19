import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/constants/app_links.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/features/explore/presentation/widgets/search_models.dart';
import 'package:tknowage/features/kyc/data/repositories/kyc_repository_provider.dart';
import 'package:tknowage/features/kyc/data/repositories/mock_kyc_repository.dart';
import 'package:tknowage/features/kyc/domain/models/kyc_status_data.dart';
import 'package:tknowage/features/kyc/presentation/providers/selfie_verification_controller.dart';
import 'package:tknowage/features/kyc/presentation/selfie_verification_screen.dart';
import 'package:tknowage/features/kyc/presentation/widgets/selfie_camera_preview.dart';
import 'package:tknowage/features/kyc/presentation/widgets/selfie_instructions_card.dart';
import 'package:tknowage/features/wallet/presentation/widgets/payout_method_tile.dart';
import 'package:tknowage/shared/presentation/components/support_legal_sheet.dart';

class TestSelfieNavigationService extends Fake implements AppNavigationService {
  String? lastPushedPath;
  bool verificationStatusNavigated = false;
  KycReviewStatus? lastStatus;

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
  void toKycVerificationStatus(
    BuildContext context, {
    bool replace = false,
    KycReviewStatus status = KycReviewStatus.underReview,
    String? capturedSelfiePath,
    bool submissionConfirmed = false,
  }) {
    verificationStatusNavigated = true;
    lastStatus = status;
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
      home: SelfieVerificationScreen(),
    ),
  );
}

void main() {
  group('SelfieVerificationScreen Widget Tests', () {
    late MockKycRepository mockRepository;
    late TestSelfieNavigationService testNav;
    late AppNavigationService previousService;

    setUp(() {
      mockRepository = MockKycRepository();
      testNav = TestSelfieNavigationService();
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

      expect(find.text('Identity Check'), findsOneWidget);
      expect(
        find.text('Position your face within the frame and follow the prompts.'),
        findsOneWidget,
      );
      expect(find.byType(SelfieCameraPreview), findsOneWidget);
      expect(find.byType(SelfieInstructionsCard), findsOneWidget);
      expect(find.text('Blink slowly'), findsOneWidget);
      expect(find.text('Next Instruction'), findsOneWidget);
      expect(find.text('Need help with verification?'), findsOneWidget);
    });

    testWidgets('tapping help button opens SupportLegalSheet',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      await tester.tap(find.text('Need help with verification?'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(SupportLegalSheet), findsOneWidget);
      expect(find.text(AppLinks.helplineDisplay), findsOneWidget);
      expect(find.text(AppLinks.supportEmail), findsOneWidget);
    });

    testWidgets(
        'advances through liveness instructions and captures selfie navigating to status screen',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      // Ensure camera loading flag is cleared
      final element = tester.element(find.byType(SelfieVerificationScreen));
      final container = ProviderScope.containerOf(element);
      container
          .read(selfieVerificationControllerProvider.notifier)
          .setCameraLoading(false);
      await tester.pump();

      // Step 0 -> Step 1
      expect(find.text('Blink slowly'), findsOneWidget);
      await tester.tap(find.text('Next Instruction'));
      await tester.pump();

      // Step 1 -> Step 2
      expect(find.text('Move head slowly'), findsOneWidget);
      await tester.tap(find.text('Next Instruction'));
      await tester.pump();

      // Step 2 -> Step 3
      expect(find.text('Stay still'), findsOneWidget);
      await tester.tap(find.text('Next Instruction'));
      await tester.pump();

      // Step 3 (Final step): Button and instruction title are both "Capture Selfie"
      expect(find.text('Capture Selfie'), findsNWidgets(2));
      final captureButton = find.descendant(
        of: find.byType(InkWell),
        matching: find.text('Capture Selfie'),
      );
      await tester.tap(captureButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Captured dialog appears
      expect(find.text('Selfie Captured'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);

      // Tap Continue in dialog
      await tester.tap(find.text('Continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(testNav.verificationStatusNavigated, true);
      expect(testNav.lastStatus, KycReviewStatus.underReview);
    });
  });
}
