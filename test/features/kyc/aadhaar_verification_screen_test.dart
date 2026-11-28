import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/features/kyc/data/repositories/kyc_repository_provider.dart';
import 'package:tknowage/features/kyc/data/repositories/mock_kyc_repository.dart';
import 'package:tknowage/features/kyc/presentation/aadhaar_verification_screen.dart';
import 'package:tknowage/features/kyc/presentation/providers/aadhaar_verification_controller.dart';
import 'package:tknowage/features/kyc/presentation/providers/kyc_submission_draft_controller.dart';
import 'package:tknowage/features/kyc/presentation/widgets/aadhaar_number_card.dart';
import 'package:tknowage/features/kyc/presentation/widgets/aadhaar_scan_section.dart';

class TestKycNavigationService extends Fake implements AppNavigationService {
  bool panNavigated = false;

  @override
  void toKycPan(BuildContext context) {
    panNavigated = true;
  }

  @override
  void maybePop(BuildContext context) {}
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

    testWidgets('renders production UI components without mock OTP or simulate capture',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      expect(find.text('Aadhaar Verification'), findsOneWidget);
      expect(find.byType(AadhaarNumberCard), findsOneWidget);
      expect(find.byType(AadhaarScanSection), findsOneWidget);
      expect(find.text('Upload Front Side'), findsOneWidget);
      expect(find.text('Upload Back Side'), findsOneWidget);
      expect(find.text('Continue to PAN Card'), findsOneWidget);

      // Verify zero demo stubs remain
      expect(find.text('Get OTP'), findsNothing);
      expect(find.text('Simulate Capture'), findsNothing);
      expect(find.textContaining('Demo interface'), findsNothing);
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

      await tester.tap(obscureButton);
      await tester.pump();
    });

    testWidgets('clicking Continue without prerequisites displays error',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      await tester.tap(find.text('Continue to PAN Card'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.text('Enter your 12-digit Aadhaar number'),
        findsOneWidget,
      );
    });

    testWidgets(
        'valid 12-digit Aadhaar, real front/back image paths, and consent saves draft & navigates to PAN',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      final element = tester.element(find.byType(AadhaarVerificationScreen));
      final container = ProviderScope.containerOf(element);

      // 1. Enter Aadhaar
      final aadhaarInput = find.descendant(
        of: find.byType(AadhaarNumberCard),
        matching: find.byType(TextField),
      );
      await tester.enterText(aadhaarInput, '123456789012');
      await tester.pump();

      // 2. Attach real file paths selected via picker state
      final aadhaarNotifier =
          container.read(aadhaarVerificationControllerProvider.notifier);
      aadhaarNotifier.setFrontCaptured(true, path: '/tmp/front.jpg');
      aadhaarNotifier.setBackCaptured(true, path: '/tmp/back.jpg');
      await tester.pump();

      expect(find.text('Front Image Selected'), findsOneWidget);
      expect(find.text('Back Image Selected'), findsOneWidget);

      // 3. Check consent
      await tester.tap(find.byType(Checkbox));
      await tester.pump();

      // 4. Continue sequentially to PAN
      await tester.tap(find.text('Continue to PAN Card'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(testNav.panNavigated, true);
      final draft = container.read(kycSubmissionDraftProvider);
      expect(draft.aadhaarNumber, '123456789012');
      expect(draft.aadhaarFrontImagePath, '/tmp/front.jpg');
      expect(draft.aadhaarBackImagePath, '/tmp/back.jpg');
    });
  });
}
