import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/features/explore/presentation/widgets/search_models.dart';
import 'package:tknowage/features/kyc/domain/models/kyc_status_data.dart';
import 'package:tknowage/features/splash/presentation/splash_screen.dart';
import 'package:tknowage/features/splash/presentation/widgets/branding.dart';
import 'package:tknowage/features/splash/presentation/widgets/floating_book.dart';
import 'package:tknowage/features/splash/presentation/widgets/footer.dart';
import 'package:tknowage/features/splash/presentation/widgets/loading_bar.dart';
import 'package:tknowage/features/wallet/presentation/widgets/payout_method_tile.dart';

class TestSplashNavService extends Fake implements AppNavigationService {
  String? lastPushedPath;
  bool onboardingNavigated = false;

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
  bool canPop(BuildContext context) => true;

  @override
  void toOnboarding(BuildContext context, {bool replace = true}) {
    onboardingNavigated = true;
  }

  @override
  void toLogin(BuildContext context, {bool clearStack = true}) {}
  @override
  void toHome(BuildContext context, {bool clearStack = true}) {}
  @override
  void toSplash(BuildContext context) {}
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

void main() {
  group('SplashScreen Widget Tests', () {
    late TestSplashNavService testNav;
    late AppNavigationService previousService;

    setUp(() {
      testNav = TestSplashNavService();
      previousService = AppNavigator.service;
      AppNavigator.service = testNav;
    });

    tearDown(() {
      AppNavigator.service = previousService;
    });

    testWidgets('renders all splash screen components properly',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
      await tester.pump();

      expect(find.byType(FloatingBook), findsOneWidget);
      expect(find.byType(Branding), findsOneWidget);
      expect(find.byType(LoadingBar), findsOneWidget);
      expect(find.byType(Footer), findsOneWidget);
    });

    testWidgets('timer triggers navigation to onboarding via AppNavigator',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
      await tester.pump();

      // Pump through splash timer duration (3 seconds)
      await tester.pump(const Duration(seconds: 4));

      expect(testNav.onboardingNavigated, true);
    });
  });
}
