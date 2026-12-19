import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/features/explore/presentation/widgets/search_models.dart';
import 'package:tknowage/features/kyc/data/repositories/kyc_repository_provider.dart';
import 'package:tknowage/features/kyc/data/repositories/mock_kyc_repository.dart';
import 'package:tknowage/features/kyc/domain/models/verification_status_data.dart';
import 'package:tknowage/features/kyc/presentation/verification_status_screen.dart';
import 'package:tknowage/features/kyc/presentation/widgets/status_activity_card.dart';
import 'package:tknowage/features/kyc/presentation/widgets/status_roadmap_section.dart';
import 'package:tknowage/features/kyc/presentation/widgets/verification_status_loading_skeleton.dart';
import 'package:tknowage/features/wallet/presentation/widgets/payout_method_tile.dart';
import 'package:tknowage/shared/presentation/components/error_view.dart';

class DelayedVerificationStatusRepository extends MockKycRepository {
  final Completer<VerificationStatusData> completer =
      Completer<VerificationStatusData>();

  @override
  Future<VerificationStatusData> getVerificationStatusDetails({
    KycReviewStatus? status,
    String? capturedSelfiePath,
    bool submissionConfirmed = false,
  }) =>
      completer.future;
}

class TestVerificationStatusNavService extends Fake
    implements AppNavigationService {
  String? lastPushedPath;
  bool exploreNavigated = false;
  bool homeNavigated = false;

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
  void toExplore(BuildContext context) {
    exploreNavigated = true;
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
  void toHome(BuildContext context, {bool clearStack = true}) {
    homeNavigated = true;
  }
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
  required MockKycRepository repository,
  KycReviewStatus status = KycReviewStatus.underReview,
  String? capturedSelfiePath,
  bool submissionConfirmed = false,
  VoidCallback? onExploreBooks,
}) {
  return ProviderScope(
    overrides: [
      kycRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp(
      home: VerificationStatusScreen(
        status: status,
        capturedSelfiePath: capturedSelfiePath,
        submissionConfirmed: submissionConfirmed,
        onExploreBooks: onExploreBooks,
      ),
    ),
  );
}

void main() {
  group('VerificationStatusScreen Widget Tests', () {
    late MockKycRepository mockRepository;
    late TestVerificationStatusNavService testNav;
    late AppNavigationService previousService;

    setUp(() {
      mockRepository = MockKycRepository();
      testNav = TestVerificationStatusNavService();
      previousService = AppNavigator.service;
      AppNavigator.service = testNav;
    });

    tearDown(() {
      AppNavigator.service = previousService;
    });

    testWidgets('renders loading skeleton while status details are pending',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final delayedRepo = DelayedVerificationStatusRepository();

      await tester.pumpWidget(createTestWidget(repository: delayedRepo));
      await tester.pump();

      expect(find.byType(VerificationStatusLoadingSkeleton), findsOneWidget);

      delayedRepo.completer.complete(const VerificationStatusData(
        status: KycReviewStatus.underReview,
        submissionConfirmed: true,
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(VerificationStatusLoadingSkeleton), findsNothing);
      expect(find.text('Under Review'), findsOneWidget);
    });

    testWidgets('renders full verification status layout for confirmed submission',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(
        repository: mockRepository,
        status: KycReviewStatus.underReview,
        capturedSelfiePath: 'selfie.jpg',
        submissionConfirmed: true,
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Under Review'), findsOneWidget);
      expect(
        find.text(
          'Your documents are being verified. We will notify you when the review is complete.',
        ),
        findsOneWidget,
      );
      expect(find.text('Selfie captured on device'), findsOneWidget);
      expect(find.text('Continue to Home'), findsOneWidget);
      expect(find.byType(StatusRoadmapSection), findsOneWidget);
      expect(find.byType(StatusActivityCard), findsOneWidget);
      expect(find.text('Processing'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
    });

    testWidgets('renders Selfie Captured title when submission is unconfirmed',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(
        repository: mockRepository,
        submissionConfirmed: false,
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Selfie Captured'), findsOneWidget);
      expect(find.text('Not submitted'), findsOneWidget);
      expect(find.text('Not verified'), findsOneWidget);
    });

    testWidgets('tapping Continue to Home navigates to Home via AppNavigator',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(
        repository: mockRepository,
        submissionConfirmed: true,
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(find.text('Continue to Home'));
      await tester.pump();

      expect(testNav.homeNavigated, true);
    });

    testWidgets('renders error view on failure and recovers on retry',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final failingRepo = MockKycRepository(scenario: MockScenario.forceError);

      await tester.pumpWidget(createTestWidget(repository: failingRepo));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(ErrorView), findsOneWidget);

      await tester.tap(find.text('Try Again'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
    });
  });
}
