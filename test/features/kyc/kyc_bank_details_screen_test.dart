import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/features/auth/domain/models/auth_session.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/auth/domain/models/verification_progress.dart';
import 'package:tknowage/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:tknowage/features/kyc/data/repositories/kyc_repository_provider.dart';
import 'package:tknowage/features/kyc/data/repositories/mock_kyc_repository.dart';
import 'package:tknowage/features/kyc/domain/models/kyc_status_data.dart';
import 'package:tknowage/features/kyc/presentation/kyc_bank_details_screen.dart';
import 'package:tknowage/features/kyc/presentation/providers/kyc_submission_draft_controller.dart';

class TestBankKycNavService extends Fake implements AppNavigationService {
  bool statusNavigated = false;
  bool confirmedSubmission = false;
  bool didMaybePop = false;

  @override
  void toKycVerificationStatus(
    BuildContext context, {
    bool replace = false,
    KycReviewStatus status = KycReviewStatus.underReview,
    String? capturedSelfiePath,
    bool submissionConfirmed = false,
  }) {
    statusNavigated = true;
    confirmedSubmission = submissionConfirmed;
  }

  @override
  void maybePop(BuildContext context) {
    didMaybePop = true;
  }
}

void main() {
  group('KycBankDetailsScreen Widget Tests', () {
    late MockKycRepository mockRepo;
    late TestBankKycNavService testNav;
    late AppNavigationService previousService;

    setUp(() {
      mockRepo = MockKycRepository();
      testNav = TestBankKycNavService();
      previousService = AppNavigator.service;
      AppNavigator.service = testNav;
    });

    tearDown(() {
      AppNavigator.service = previousService;
    });

    testWidgets('shows warning notice when Aadhaar or PAN docs are missing from draft',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [kycRepositoryProvider.overrideWithValue(mockRepo)],
          child: const MaterialApp(home: KycBankDetailsScreen()),
        ),
      );
      await tester.pump();

      expect(
        find.textContaining('Mandatory Aadhaar items incomplete'),
        findsOneWidget,
      );
      expect(find.text('Complete Aadhaar First'), findsOneWidget);
    });

    testWidgets('submitting valid bank details with complete draft calls submitFullKyc and navigates',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [kycRepositoryProvider.overrideWithValue(mockRepo)],
          child: const MaterialApp(home: KycBankDetailsScreen()),
        ),
      );
      await tester.pump();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(KycBankDetailsScreen)),
      );
      container.read(kycSubmissionDraftProvider.notifier).setAadhaarDetails(
            aadhaarNumber: '123456789012',
            frontImagePath: '/tmp/f.jpg',
            backImagePath: '/tmp/b.jpg',
          );
      container.read(kycSubmissionDraftProvider.notifier).setPanDetails(
            fullName: 'Rohan Verma',
            panNumber: 'ABCDE1234F',
            panImagePath: '/tmp/pan.jpg',
          );
      await tester.pump();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Rohan Verma');
      await tester.enterText(fields.at(1), 'HDFC Bank');
      await tester.enterText(fields.at(2), 'HDFC0001234');
      await tester.enterText(fields.at(3), '123456789012');
      await tester.enterText(fields.at(4), '123456789012');
      await tester.pump();

      await tester.tap(find.text('Submit KYC Documents'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(testNav.statusNavigated, true);
      expect(testNav.confirmedSubmission, true);
    });

    testWidgets(
        'Account Holder Name starts empty and Back to PAN Verification pops cleanly',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            kycRepositoryProvider.overrideWithValue(mockRepo),
            authSessionProvider.overrideWith(() => _AuthenticatedSessionStub()),
          ],
          child: const MaterialApp(home: KycBankDetailsScreen()),
        ),
      );
      await tester.pump();

      final holderField = tester.widget<TextFormField>(
        find.byType(TextFormField).at(0),
      );
      expect(holderField.controller?.text, isEmpty);

      await tester.ensureVisible(find.text('Back to PAN Verification'));
      await tester.tap(find.text('Back to PAN Verification'));
      await tester.pump();

      expect(testNav.didMaybePop, true);
    });

    testWidgets('tapping Skip Bank & Submit Aadhaar submits without bank validators',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            kycRepositoryProvider.overrideWithValue(mockRepo),
            authSessionProvider.overrideWith(() => _AuthenticatedSessionStub()),
          ],
          child: const MaterialApp(home: KycBankDetailsScreen()),
        ),
      );
      await tester.pump();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(KycBankDetailsScreen)),
      );
      container.read(kycSubmissionDraftProvider.notifier).setAadhaarDetails(
            aadhaarNumber: '123456789012',
            frontImagePath: '/tmp/f.jpg',
            backImagePath: '/tmp/b.jpg',
          );
      await tester.pump();

      await tester.ensureVisible(find.text('Skip Bank & Submit Aadhaar'));
      await tester.tap(find.text('Skip Bank & Submit Aadhaar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(testNav.statusNavigated, isTrue);
      expect(testNav.confirmedSubmission, isTrue);
      final updatedUser = container.read(authSessionProvider).user;
      expect(
        updatedUser?.verificationProgress?.serverKycStatus,
        ServerKycStatus.pending,
      );
      expect(updatedUser?.verificationProgress?.isBankDetailsSkipped, isTrue);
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
