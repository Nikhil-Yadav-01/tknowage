import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/auth/domain/models/auth_session.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:tknowage/features/kyc/data/repositories/kyc_repository_provider.dart';
import 'package:tknowage/features/kyc/data/repositories/mock_kyc_repository.dart';
import 'package:tknowage/features/kyc/presentation/pan_verification_screen.dart';
import 'package:tknowage/features/kyc/presentation/providers/kyc_submission_draft_controller.dart';
import 'package:tknowage/features/kyc/presentation/providers/pan_verification_controller.dart';
import 'package:tknowage/features/kyc/presentation/widgets/kyc_step_progress.dart';
import 'package:tknowage/features/kyc/presentation/widgets/pan_form_section.dart';
import 'package:tknowage/features/kyc/presentation/widgets/pan_upload_section.dart';

class TestPanNavigationService extends Fake implements AppNavigationService {
  bool bankDetailsNavigated = false;
  bool didMaybePop = false;

  @override
  void toKycBankDetails(BuildContext context) {
    bankDetailsNavigated = true;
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

    testWidgets('renders production PAN UI components without simulate capture',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      expect(find.byType(KycStepProgress), findsOneWidget);
      expect(find.text('PAN Card Verification (Optional)'), findsOneWidget);
      expect(find.byType(PanFormSection), findsOneWidget);
      expect(find.text('Full Name (as per PAN Card)'), findsOneWidget);
      expect(find.text('Permanent Account Number (PAN)'), findsOneWidget);
      expect(find.byType(PanUploadSection), findsOneWidget);
      expect(find.text('PAN Card Photo Upload'), findsOneWidget);
      expect(find.text('Continue to Bank Details'), findsOneWidget);
      expect(find.text('Skip PAN for Now'), findsOneWidget);
      expect(find.text('Back to Previous Step'), findsOneWidget);
      expect(find.text('Simulate Camera Capture'), findsNothing);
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

      await tester.tap(find.text('Continue to Bank Details'));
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
      await tester.enterText(textFields.at(0), 'Rohit Sharma');
      await tester.enterText(textFields.at(1), 'INVALID123');
      await tester.pump();

      await tester.tap(find.text('Continue to Bank Details'));
      await tester.pump();

      expect(
        find.text('Enter a valid 10-character PAN (e.g. ABCDE1234F)'),
        findsOneWidget,
      );
    });

    testWidgets(
        'complete valid PAN submission saves to draft and navigates to Bank Details',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createTestWidget(repository: mockRepository));
      await tester.pump();

      final element = tester.element(find.byType(PanVerificationScreen));
      final container = ProviderScope.containerOf(element);

      final textFields = find.byType(TextFormField);
      await tester.enterText(textFields.at(0), 'Rohit Sharma');
      await tester.enterText(textFields.at(1), 'ABCDE1234F');
      await tester.pump();

      // Provide selected real document file metadata
      container.read(panVerificationControllerProvider.notifier).setUploadedFile(
            name: 'pan_card.jpg',
            size: 1024 * 250,
            path: '/tmp/pan_card.jpg',
          );
      await tester.pump();

      await tester.tap(find.text('Continue to Bank Details'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(testNav.bankDetailsNavigated, true);
      final draft = container.read(kycSubmissionDraftProvider);
      expect(draft.panNumber, 'ABCDE1234F');
      expect(draft.panImagePath, '/tmp/pan_card.jpg');
    });

    testWidgets('Full Name starts empty even when user session has a name',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            kycRepositoryProvider.overrideWithValue(mockRepository),
            authSessionProvider.overrideWith(() => _AuthenticatedSessionStub()),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const PanVerificationScreen(),
          ),
        ),
      );
      await tester.pump();

      final nameField = tester.widget<TextFormField>(
        find.byType(TextFormField).at(0),
      );
      expect(nameField.controller?.text, isEmpty);
    });
  });
}

class _AuthenticatedSessionStub extends AuthSessionNotifier {
  @override
  AuthSession build() => const AuthSession(
        user: AuthUser(
          id: 'u_1',
          name: 'Aarav Sharma',
          email: 'aarav@example.com',
          phoneNumber: '9876543210',
          token: 'tok',
        ),
      );
}
