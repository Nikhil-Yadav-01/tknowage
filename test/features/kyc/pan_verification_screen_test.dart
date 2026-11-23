import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/kyc/data/repositories/kyc_repository_provider.dart';
import 'package:tknowage/features/kyc/data/repositories/mock_kyc_repository.dart';
import 'package:tknowage/features/kyc/presentation/pan_verification_screen.dart';
import 'package:tknowage/features/kyc/presentation/widgets/kyc_step_progress.dart';
import 'package:tknowage/features/kyc/presentation/widgets/pan_form_section.dart';
import 'package:tknowage/features/kyc/presentation/widgets/pan_upload_section.dart';

class TestPanNavigationService extends Fake implements AppNavigationService {
  bool selfieNavigated = false;
  bool didMaybePop = false;

  @override
  void toKycSelfie(BuildContext context, {bool replace = false}) {
    selfieNavigated = true;
  }

  @override
  void maybePop(BuildContext context) {
    didMaybePop = true;
  }

  @override
  bool canPop(BuildContext context) => true;
}

Widget createTestWidget({
  required MockKycRepository repository,
}) {
  return ProviderScope(
    overrides: [
      kycRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: const PanVerificationScreen(),
    ),
  );
}

void main() {
  group('PanVerificationScreen Widget Tests', () {
    late MockKycRepository mockRepository;
    late TestPanNavigationService testNav;
    late AppNavigationService previousService;

    setUp(() {
      mockRepository = MockKycRepository();
      testNav = TestPanNavigationService();
      previousService = AppNavigator.service;
      AppNavigator.service = testNav;
    });

    tearDown(() {
      AppNavigator.service = previousService;
    });

    testWidgets('renders all initial UI components properly', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      expect(find.byType(KycStepProgress), findsOneWidget);
      expect(find.text('PAN Card Verification'), findsOneWidget);
      expect(find.byType(PanFormSection), findsOneWidget);
      expect(find.text('Full Name (as per PAN Card)'), findsOneWidget);
      expect(find.text('Permanent Account Number (PAN)'), findsOneWidget);
      expect(find.byType(PanUploadSection), findsOneWidget);
      expect(find.text('PAN Card Photo Upload'), findsOneWidget);
      expect(find.text('Continue to Verification'), findsOneWidget);
      expect(find.text('Back to Previous Step'), findsOneWidget);
    });

    testWidgets('tapping Back to Previous Step calls AppNavigator.maybePop',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      await tester.tap(find.text('Back to Previous Step'));
      await tester.pump();

      expect(testNav.didMaybePop, true);
    });

    testWidgets('submitting empty form displays validation errors',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      await tester.tap(find.text('Continue to Verification'));
      await tester.pump();

      expect(find.text('Enter full name as printed on PAN'), findsOneWidget);
      expect(find.text('Enter your 10-character PAN'), findsOneWidget);
    });

    testWidgets('entering invalid PAN format shows regex validation error',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      final textFields = find.byType(TextFormField);
      // Name field
      await tester.enterText(textFields.at(0), 'Rohit Sharma');
      // PAN field
      await tester.enterText(textFields.at(1), 'INVALID123');
      await tester.pump();

      await tester.tap(find.text('Continue to Verification'));
      await tester.pump();

      expect(
        find.text('Enter a valid 10-character PAN (e.g. ABCDE1234F)'),
        findsOneWidget,
      );
    });

    testWidgets('simulate capture updates upload section state',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      expect(find.text('Upload PAN Card Front Image'), findsOneWidget);

      await tester.tap(find.text('Simulate Camera Capture'));
      await tester.pump();

      expect(find.text('pan_card_front_scan.jpg'), findsOneWidget);
      expect(find.text('PAN card photo captured'), findsOneWidget);
    });

    testWidgets('complete valid form submission navigates to selfie screen',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      final textFields = find.byType(TextFormField);
      await tester.enterText(textFields.at(0), 'Rohit Sharma');
      await tester.enterText(textFields.at(1), 'ABCDE1234F');
      await tester.pump();

      // Simulate capturing document photo
      await tester.tap(find.text('Simulate Camera Capture'));
      await tester.pump();

      // Tap submit
      await tester.tap(find.text('Continue to Verification'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(testNav.selfieNavigated, true);
    });
  });
}
