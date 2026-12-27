import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/storage/local_storage.dart';
import 'package:tknowage/features/auth/data/repositories/auth_repository_provider.dart';
import 'package:tknowage/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/auth/domain/models/otp_verification_state.dart';
import 'package:tknowage/features/auth/domain/models/signup_form_state.dart';
import 'package:tknowage/features/auth/presentation/providers/signup_controller.dart';
import 'package:tknowage/features/auth/presentation/signup_screen.dart';
import 'package:tknowage/features/auth/presentation/widgets/signup_steps.dart';
import 'package:tknowage/features/explore/presentation/widgets/search_models.dart';
import 'package:tknowage/features/kyc/domain/models/kyc_status_data.dart';
import 'package:tknowage/features/wallet/presentation/widgets/payout_method_tile.dart';
import 'package:tknowage/shared/presentation/components/app_search_bar.dart';
import 'package:tknowage/shared/presentation/components/t9a_map_view.dart';

class TestSignupNavigationService extends Fake implements AppNavigationService {
  String? lastPushedPath;
  bool homeNavigated = false;
  bool loginNavigated = false;
  bool maybePopCalled = false;
  bool kycStatusNavigated = false;
  OtpVerificationQuery? lastOtpQuery;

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
  void toKycStatus(BuildContext context) {
    kycStatusNavigated = true;
  }

  @override
  void toSplash(BuildContext context) {}
  @override
  void toOnboarding(BuildContext context, {bool replace = true}) {}
  @override
  void toLogin(BuildContext context, {bool clearStack = true}) {
    loginNavigated = true;
  }
  @override
  void toOtp(BuildContext context, {required String phoneNumber}) {}
  @override
  void toOtpVerification(
    BuildContext context, {
    required OtpVerificationQuery query,
  }) {
    lastOtpQuery = query;
  }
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
  SignupFormState? initialFormState,
  VoidCallback? onLogin,
  VoidCallback? onCompleteKyc,
  VoidCallback? onExploreBooks,
}) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(repository),
      if (initialFormState != null)
        signupControllerProvider.overrideWith(
          () => _TestSignupController(initialFormState),
        ),
    ],
    child: MaterialApp(
      home: SignupScreen(
        onLogin: onLogin,
        onCompleteKyc: onCompleteKyc,
        onExploreBooks: onExploreBooks,
      ),
    ),
  );
}

class _TestSignupController extends SignupController {
  final SignupFormState _seed;
  _TestSignupController(this._seed);

  @override
  SignupFormState build() => _seed;
}

void main() {
  group('SignupStep1Screen Widget Tests', () {
    setUpAll(T9AMapConfig.enableOfflineTestTiles);
    tearDownAll(T9AMapConfig.reset);

    late MockAuthRepository mockRepository;
    late TestSignupNavigationService testNav;
    late AppNavigationService previousService;

    setUp(() {
      LocalStorage.reset();
      mockRepository = MockAuthRepository();
      testNav = TestSignupNavigationService();
      previousService = AppNavigator.service;
      AppNavigator.service = testNav;
    });

    tearDown(() {
      LocalStorage.reset();
      AppNavigator.service = previousService;
    });

    testWidgets('renders initial Step 1 components properly', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      expect(find.text('Create Your Account'), findsOneWidget);
      expect(find.text('Personal Details'), findsOneWidget);
      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text('Date of Birth'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
      expect(find.text('Log In'), findsOneWidget);
    });

    testWidgets('tapping Continue with empty fields triggers form validation',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      await tester.tap(find.text('Continue'));
      await tester.pump();

      expect(find.text('Please enter your full name'), findsOneWidget);
      expect(find.text('Please enter email address'), findsOneWidget);
    });

    testWidgets('tapping Log In navigates back via maybePop', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      await tester.tap(find.text('Log In'));
      await tester.pump();

      expect(testNav.maybePopCalled, true);
    });

    testWidgets('filling Step 1 fields advances to Step 2', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(0), 'Aditya Kumar');
      await tester.enterText(textFields.at(1), '9876543210');
      await tester.enterText(textFields.at(2), 'aditya@example.com');
      await tester.enterText(textFields.at(3), '01/01/1998');
      await tester.pump();

      await tester.tap(find.text('Continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Account Security & Role'), findsOneWidget);
      expect(find.text('Account & Address'), findsOneWidget);
    });

    testWidgets('Step 5 completed screen sends OTP and navigates to mobile OTP before KYC',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final completedState = const SignupFormState(
        currentStep: 5,
        fullName: 'Aditya Kumar',
        mobile: '9876543210',
        email: 'aditya@example.com',
      );

      await tester.pumpWidget(createTestWidget(
        repository: mockRepository,
        initialFormState: completedState,
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Welcome to T9A!'), findsOneWidget);
      expect(find.text('Complete KYC'), findsOneWidget);
      expect(find.text('Back to Login'), findsOneWidget);

      await tester.tap(find.text('Complete KYC'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(testNav.lastOtpQuery, isNotNull);
      expect(testNav.lastOtpQuery?.identifier, '9876543210');
      expect(
        testNav.lastOtpQuery?.flow,
        OtpVerificationFlow.postSignupKyc,
      );
      expect(testNav.homeNavigated, false);

      await tester.tap(find.text('Back to Login'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(testNav.loginNavigated, true);
      expect(testNav.homeNavigated, false);
    });

    testWidgets('submitting Step 4 stops at Step 5 without auto-navigating to OTP',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final step4State = SignupFormState(
        currentStep: 4,
        fullName: 'Aditya Kumar',
        mobile: '9876543210',
        email: 'aditya@example.com',
        dob: DateTime(1998, 1, 1),
        password: 'Password1!',
        confirmPassword: 'Password1!',
        roleId: 1,
        userType: 'Reader',
        address: '123 Mall Road',
        city: 'Kanpur',
        stateName: 'Uttar Pradesh',
        pincode: '208001',
        latitude: 26.4499,
        longitude: 80.3319,
      );

      await tester.pumpWidget(createTestWidget(
        repository: mockRepository,
        initialFormState: step4State,
      ));
      await tester.pump();

      expect(find.byType(T9AMapView), findsOneWidget);
      await tester.tap(find.text('Confirm Location'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Welcome to T9A!'), findsOneWidget);
      expect(find.text('Complete KYC'), findsOneWidget);
      expect(testNav.lastOtpQuery, isNull);
      expect(LocalStorage.hasPendingSignupWelcome, true);
    });

    testWidgets('Step 4 renders search bar above map without overlapping controls on small viewport',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final step4State = SignupFormState(
        currentStep: 4,
        fullName: 'Aditya Kumar',
        mobile: '9876543210',
        email: 'aditya@example.com',
        dob: DateTime(1998, 1, 1),
        password: 'Password1!',
        confirmPassword: 'Password1!',
        roleId: 1,
        userType: 'Reader',
        address: '123 Mall Road',
        city: 'Kanpur',
        stateName: 'Uttar Pradesh',
        pincode: '208001',
        latitude: 26.4499,
        longitude: 80.3319,
      );

      await tester.pumpWidget(createTestWidget(
        repository: mockRepository,
        initialFormState: step4State,
      ));
      await tester.pump();

      final searchRect = tester.getRect(find.byTooltip('Search location'));
      final zoomInRect = tester.getRect(find.byTooltip('Zoom in'));
      final gpsRect = tester.getRect(find.byTooltip('Detect current location'));

      // Search icon sits cleanly above the map controls without vertical overlap
      expect(searchRect.bottom <= gpsRect.top, isTrue);
      expect(gpsRect.overlaps(zoomInRect), isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'Step 4 uses single right-side search icon and submits on tap',
        (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final searchCtrl = TextEditingController();
      addTearDown(searchCtrl.dispose);
      String? submittedQuery;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SignupStep4(
              locationSearchController: searchCtrl,
              onUseCurrentLocation: () {},
              onConfirmLocation: () {},
              onSearchSubmitted: (q) => submittedQuery = q,
              latitude: 12.9716,
              longitude: 77.5946,
              city: 'Bengaluru',
              state: 'Karnataka',
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(AppSearchBar), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppSearchBar),
          matching: find.byIcon(Icons.search_rounded),
        ),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextFormField), 'Koramangala');
      await tester.pump();
      await tester.tap(find.byTooltip('Search location'));
      await tester.pump();

      expect(submittedQuery, 'Koramangala');
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'Step 4 duplicate email/mobile error redirects to Step 1, highlights both, focuses mobile, and clears on typing',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final duplicateRepo = _DuplicateErrorAuthRepository(
          const ServerFailure('Email or mobile already exists', 409),
        );
        final step4State = SignupFormState(
          currentStep: 4,
          fullName: 'Aditya Kumar',
          mobile: '9876543210',
          email: 'aditya@example.com',
          dob: DateTime(1998, 1, 1),
          password: 'Password1!',
          confirmPassword: 'Password1!',
          roleId: 1,
          userType: 'Reader',
          address: '123 Mall Road',
          city: 'Kanpur',
          stateName: 'Uttar Pradesh',
          pincode: '208001',
          latitude: 26.4499,
          longitude: 80.3319,
        );

        await tester.pumpWidget(createTestWidget(
          repository: duplicateRepo,
          initialFormState: step4State,
        ));
        await tester.pump();

        await tester.tap(find.text('Confirm Location'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));
        await tester.pump(const Duration(milliseconds: 350));

        // Moved to Step 1 with both Email and Mobile highlighted inline inside the form.
        expect(find.text('Personal Details'), findsOneWidget);
        final formErrors = find.descendant(
          of: find.byType(Form),
          matching: find.text('Email or mobile already exists'),
        );
        expect(formErrors, findsNWidgets(2));

        // Editing mobile clears only mobile's server error immediately.
        await tester.enterText(
          find.widgetWithText(TextFormField, '9876543210'),
          '9876543211',
        );
        await tester.pump();
        expect(formErrors, findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'typing in Step 1 Full Name does not validate untouched fields until Continue is tapped',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(createTestWidget(repository: mockRepository));
        await tester.pump();

        await tester.enterText(find.byType(TextFormField).at(0), 'A');
        await tester.pump();

        // Untouched fields must NOT show validation errors while typing first field.
        expect(find.text('Please enter email address'), findsNothing);

        // Once Continue is tapped, errors appear and live-clear as user fixes them.
        await tester.tap(find.text('Continue'));
        await tester.pump();
        expect(find.text('Please enter email address'), findsOneWidget);

        await tester.enterText(find.byType(TextFormField).at(2), 'a@b.com');
        await tester.pump();
        expect(find.text('Please enter email address'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Step 1 renders optional Gender chips and allows select and deselect',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(createTestWidget(repository: mockRepository));
        await tester.pump();

        expect(find.text('Gender (Optional)'), findsOneWidget);
        expect(find.widgetWithText(ChoiceChip, 'Male'), findsOneWidget);
        expect(find.widgetWithText(ChoiceChip, 'Female'), findsOneWidget);
        expect(find.widgetWithText(ChoiceChip, 'Other'), findsOneWidget);
        expect(
          find.widgetWithText(ChoiceChip, 'Prefer not to say'),
          findsOneWidget,
        );

        await tester.tap(find.widgetWithText(ChoiceChip, 'Male'));
        await tester.pump();
        expect(
          tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Male')).selected,
          isTrue,
        );

        // Tapping again clears selection because the field is optional.
        await tester.tap(find.widgetWithText(ChoiceChip, 'Male'));
        await tester.pump();
        expect(
          tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Male')).selected,
          isFalse,
        );
        expect(tester.takeException(), isNull);
      },
    );
  });
}

class _DuplicateErrorAuthRepository extends MockAuthRepository {
  final Object error;
  _DuplicateErrorAuthRepository(this.error);

  @override
  Future<AuthUser> registerUser({required SignupFormState data}) async {
    throw error;
  }
}
