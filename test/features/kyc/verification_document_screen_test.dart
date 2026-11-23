import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/kyc/data/repositories/kyc_repository_provider.dart';
import 'package:tknowage/features/kyc/data/repositories/mock_kyc_repository.dart';
import 'package:tknowage/features/kyc/domain/models/verification_document_item.dart';
import 'package:tknowage/features/kyc/domain/repositories/kyc_repository.dart';
import 'package:tknowage/features/kyc/presentation/verification_document_screen.dart';
import 'package:tknowage/features/kyc/presentation/widgets/verification_document_card.dart';
import 'package:tknowage/features/kyc/presentation/widgets/verification_document_loading_skeleton.dart';
import 'package:tknowage/shared/presentation/components/error_view.dart';

class DelayedKycRepository extends MockKycRepository {
  final Completer<List<VerificationDocumentItem>> completer =
      Completer<List<VerificationDocumentItem>>();

  @override
  Future<List<VerificationDocumentItem>> getVerificationDocuments() =>
      completer.future;
}

class FailingKycRepository extends MockKycRepository {
  bool shouldSucceed = false;

  @override
  Future<List<VerificationDocumentItem>> getVerificationDocuments() async {
    if (!shouldSucceed) {
      throw const ServerFailure('Could not load verification documents.');
    }
    return super.getVerificationDocuments();
  }
}

class TestKycNavigationService extends Fake implements AppNavigationService {
  bool didNavigateToKycAadhaar = false;
  bool didNavigateToKycPassport = false;
  bool didNavigateToKycPan = false;
  bool didMaybePop = false;

  @override
  void toKycAadhaar(BuildContext context) {
    didNavigateToKycAadhaar = true;
  }

  @override
  void toKycPassport(BuildContext context) {
    didNavigateToKycPassport = true;
  }

  @override
  void toKycPan(BuildContext context) {
    didNavigateToKycPan = true;
  }

  @override
  void maybePop(BuildContext context) {
    didMaybePop = true;
  }
}

void main() {
  Widget buildTestWidget({required KycRepository repository}) {
    return ProviderScope(
      overrides: [
        kycRepositoryProvider.overrideWithValue(repository),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: const VerificationDocumentScreen(),
      ),
    );
  }

  group('VerificationDocumentScreen Widget Tests', () {
    testWidgets('renders loading skeleton while documents are loading',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final delayedRepo = DelayedKycRepository();

      await tester.pumpWidget(buildTestWidget(repository: delayedRepo));
      await tester.pump();

      expect(find.byType(VerificationDocumentLoadingSkeleton), findsOneWidget);

      delayedRepo.completer.complete(MockKycRepository.defaultDocuments);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(VerificationDocumentLoadingSkeleton), findsNothing);
      expect(find.byType(VerificationDocumentCard), findsNWidgets(5));
    });

    testWidgets('renders full verification documents list', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = MockKycRepository();

      await tester.pumpWidget(buildTestWidget(repository: repo));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Choose Verification Document'), findsOneWidget);
      expect(find.byType(VerificationDocumentCard), findsNWidgets(5));
      expect(find.text('Aadhaar Card'), findsOneWidget);
      expect(find.text('Passport'), findsOneWidget);
      expect(find.text('Voter ID'), findsOneWidget);
      expect(find.text('Driving Licence'), findsOneWidget);
      expect(find.text('PAN Card'), findsOneWidget);
      expect(
        find.text('Your documents are handled securely'),
        findsOneWidget,
      );
    });

    testWidgets('tapping Aadhaar Card navigates via AppNavigator',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final testNav = TestKycNavigationService();
      final prevNav = AppNavigator.service;
      AppNavigator.service = testNav;
      addTearDown(() => AppNavigator.service = prevNav);

      final repo = MockKycRepository();

      await tester.pumpWidget(buildTestWidget(repository: repo));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final aadhaarCard = find.text('Aadhaar Card');
      expect(aadhaarCard, findsOneWidget);

      await tester.tap(aadhaarCard);
      await tester.pump();

      expect(testNav.didNavigateToKycAadhaar, true);
    });

    testWidgets('tapping Passport navigates via AppNavigator', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final testNav = TestKycNavigationService();
      final prevNav = AppNavigator.service;
      AppNavigator.service = testNav;
      addTearDown(() => AppNavigator.service = prevNav);

      final repo = MockKycRepository();

      await tester.pumpWidget(buildTestWidget(repository: repo));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final passportCard = find.text('Passport');
      expect(passportCard, findsOneWidget);

      await tester.tap(passportCard);
      await tester.pump();

      expect(testNav.didNavigateToKycPassport, true);
    });

    testWidgets('tapping PAN Card navigates via AppNavigator', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final testNav = TestKycNavigationService();
      final prevNav = AppNavigator.service;
      AppNavigator.service = testNav;
      addTearDown(() => AppNavigator.service = prevNav);

      final repo = MockKycRepository();

      await tester.pumpWidget(buildTestWidget(repository: repo));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final panCard = find.text('PAN Card');
      expect(panCard, findsOneWidget);

      await tester.tap(panCard);
      await tester.pump();

      expect(testNav.didNavigateToKycPan, true);
    });

    testWidgets(
        'tapping Voter ID displays informative feedback snackbar',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = MockKycRepository();

      await tester.pumpWidget(buildTestWidget(repository: repo));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final voterIdCard = find.text('Voter ID');
      expect(voterIdCard, findsOneWidget);

      await tester.tap(voterIdCard);
      await tester.pump();

      expect(
        find.textContaining('Voter ID verification screen not connected'),
        findsOneWidget,
      );
    });

    testWidgets('renders error view on failure and recovers on retry',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final failingRepo = FailingKycRepository();

      await tester.pumpWidget(buildTestWidget(repository: failingRepo));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(ErrorView), findsOneWidget);

      failingRepo.shouldSucceed = true;

      final retryBtn = find.text('Try Again');
      expect(retryBtn, findsOneWidget);
      await tester.tap(retryBtn);

      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(ErrorView), findsNothing);
      expect(find.byType(VerificationDocumentCard), findsNWidgets(5));
    });
  });
}
