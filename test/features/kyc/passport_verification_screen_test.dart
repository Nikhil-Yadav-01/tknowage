import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/features/explore/presentation/widgets/search_models.dart';
import 'package:tknowage/features/kyc/data/repositories/kyc_repository_provider.dart';
import 'package:tknowage/features/kyc/data/repositories/mock_kyc_repository.dart';
import 'package:tknowage/features/kyc/domain/models/kyc_status_data.dart';
import 'package:tknowage/features/kyc/presentation/passport_verification_screen.dart';
import 'package:tknowage/features/kyc/presentation/providers/passport_verification_controller.dart';
import 'package:tknowage/features/kyc/presentation/widgets/passport_form_section.dart';
import 'package:tknowage/features/kyc/presentation/widgets/passport_next_step_card.dart';
import 'package:tknowage/features/kyc/presentation/widgets/passport_progress_header.dart';
import 'package:tknowage/features/kyc/presentation/widgets/passport_upload_section.dart';
import 'package:tknowage/features/wallet/presentation/widgets/payout_method_tile.dart';

class TestPassportNavigationService extends Fake implements AppNavigationService {
  String? lastPushedPath;
  bool selfieNavigated = false;
  bool didMaybePop = false;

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
    didMaybePop = true;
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
      home: PassportVerificationScreen(),
    ),
  );
}

void main() {
  group('PassportVerificationScreen Widget Tests', () {
    late MockKycRepository mockRepository;
    late TestPassportNavigationService testNav;
    late AppNavigationService previousService;

    setUp(() {
      mockRepository = MockKycRepository();
      testNav = TestPassportNavigationService();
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

      expect(find.byType(PassportProgressHeader), findsOneWidget);
      expect(find.text('Passport Verification'), findsOneWidget);
      expect(find.text('STEP 2 OF 4'), findsOneWidget);
      expect(find.byType(PassportFormSection), findsOneWidget);
      expect(find.text('Passport Number'), findsOneWidget);
      expect(find.text('Date of Issue'), findsOneWidget);
      expect(find.text('Date of Expiry'), findsOneWidget);
      expect(find.byType(PassportUploadSection), findsOneWidget);
      expect(find.text('Front Page Upload'), findsOneWidget);
      expect(find.byType(PassportNextStepCard), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
      expect(find.text("I'll complete this later"), findsOneWidget);
    });

    testWidgets('tapping complete later calls AppNavigator.maybePop',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      await tester.tap(find.text("I'll complete this later"));
      await tester.pump();

      expect(testNav.didMaybePop, true);
    });

    testWidgets('submitting empty form displays validation error',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      await tester.tap(find.text('Continue'));
      await tester.pump();

      expect(find.text('Enter passport number'), findsOneWidget);
    });

    testWidgets(
        'valid form with dates and uploaded file submits and navigates to selfie screen',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      // 1. Enter passport number
      final input = find.descendant(
        of: find.byType(PassportFormSection),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(input, 'A9876543');
      await tester.pump();

      // 2. Set dates and file in controller state
      final element = tester.element(find.byType(PassportVerificationScreen));
      final container = ProviderScope.containerOf(element);
      final now = DateTime.now();
      container
          .read(passportVerificationControllerProvider.notifier)
          .setIssueDate(DateTime(now.year - 2, 1, 1));
      container
          .read(passportVerificationControllerProvider.notifier)
          .setExpiryDate(DateTime(now.year + 8, 1, 1));
      container
          .read(passportVerificationControllerProvider.notifier)
          .setUploadedFile(
            name: 'passport_front.jpg',
            size: 1024 * 300,
          );
      await tester.pump();

      // Verify date texts updated
      expect(find.text('01/01/${now.year - 2}'), findsOneWidget);
      expect(find.text('01/01/${now.year + 8}'), findsOneWidget);

      // 3. Tap Continue
      await tester.tap(find.text('Continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(testNav.selfieNavigated, true);
    });
  });
}
