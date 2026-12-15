import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/constants/app_links.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/core/utils/external_link_service.dart';
import 'package:tknowage/features/kyc/data/repositories/kyc_repository_provider.dart';
import 'package:tknowage/features/kyc/data/repositories/mock_kyc_repository.dart';
import 'package:tknowage/features/kyc/domain/models/kyc_status_data.dart';
import 'package:tknowage/features/kyc/domain/repositories/kyc_repository.dart';
import 'package:tknowage/features/kyc/presentation/kyc_status_screen.dart';
import 'package:tknowage/features/kyc/presentation/widgets/kyc_benefits_card.dart';
import 'package:tknowage/features/kyc/presentation/widgets/kyc_hero_section.dart';
import 'package:tknowage/features/kyc/presentation/widgets/kyc_requirements_card.dart';
import 'package:tknowage/features/kyc/presentation/widgets/kyc_security_footer.dart';
import 'package:tknowage/features/kyc/presentation/widgets/kyc_status_loading_skeleton.dart';
import 'package:tknowage/shared/presentation/components/error_view.dart';

class DelayedKycRepository extends MockKycRepository {
  final Completer<KycStatusData> completer = Completer<KycStatusData>();

  @override
  Future<KycStatusData> getKycStatus() => completer.future;
}

class FailingKycRepository extends MockKycRepository {
  bool shouldSucceed = false;

  @override
  Future<KycStatusData> getKycStatus() async {
    if (!shouldSucceed) {
      throw const ServerFailure('Could not load identity verification status.');
    }
    return super.getKycStatus();
  }
}

class TestKycNavigationService extends Fake implements AppNavigationService {
  bool didNavigateToKycDocument = false;
  bool didMaybePop = false;

  @override
  void toKycDocument(BuildContext context) {
    didNavigateToKycDocument = true;
  }

  @override
  void maybePop(BuildContext context) {
    didMaybePop = true;
  }

  @override
  void pop<T extends Object?>(BuildContext context, [T? result]) {
    Navigator.of(context).pop(result);
  }
}

void main() {
  Widget buildTestWidget({
    required KycRepository repository,
    ExternalLinkService? externalLinkService,
  }) {
    return ProviderScope(
      overrides: [
        kycRepositoryProvider.overrideWithValue(repository),
        if (externalLinkService != null)
          externalLinkServiceProvider.overrideWithValue(externalLinkService),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: const KycStatusScreen(),
      ),
    );
  }

  group('KycStatusScreen Widget Tests', () {
    testWidgets('renders loading skeleton while status is loading',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final delayedRepo = DelayedKycRepository();

      await tester.pumpWidget(buildTestWidget(repository: delayedRepo));
      await tester.pump();

      expect(find.byType(KycStatusLoadingSkeleton), findsOneWidget);

      delayedRepo.completer.complete(const KycStatusData());
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(KycStatusLoadingSkeleton), findsNothing);
      expect(find.byType(KycHeroSection), findsOneWidget);
    });

    testWidgets('renders full KYC status screen layout', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = MockKycRepository();

      await tester.pumpWidget(buildTestWidget(repository: repo));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(KycHeroSection), findsOneWidget);
      expect(find.text('Verify Your Identity'), findsOneWidget);
      expect(find.byType(KycRequirementsCard), findsOneWidget);
      expect(find.text('Why is this required?'), findsOneWidget);
      expect(find.byType(KycBenefitsCard), findsOneWidget);
      expect(find.text('Member Benefits'), findsOneWidget);
      expect(find.byType(KycSecurityFooter), findsOneWidget);
      expect(find.text('Start Identity Verification'), findsOneWidget);
      expect(find.text('GDPR Compliant'), findsOneWidget);
      expect(find.text('Est. 2 mins'), findsOneWidget);
    });

    testWidgets('tapping Privacy Policy opens bottom sheet modal',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = MockKycRepository();
      final spyLinks = _SpyKycExternalLinkService();

      await tester.pumpWidget(
        buildTestWidget(repository: repo, externalLinkService: spyLinks),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final privacyLink = find.textContaining('Privacy Policy');
      expect(privacyLink, findsOneWidget);

      await tester.tap(privacyLink);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Privacy Policy'), findsOneWidget);
      expect(
        find.textContaining('The official privacy policy'),
        findsOneWidget,
      );

      await tester.tap(find.text('Full Privacy Policy'));
      await tester.pump();
      await tester.tap(find.text('Terms of Service'));
      await tester.pump();
      expect(
        spyLinks.openedUrls,
        [AppLinks.privacyPolicyUrl, AppLinks.termsUrl],
      );

      final closeBtn = find.text('Close');
      expect(closeBtn, findsOneWidget);
      await tester.tap(closeBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Close'), findsNothing);
    });

    testWidgets(
        'tapping Start Identity Verification navigates via AppNavigator',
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

      final startBtn = find.text('Start Identity Verification');
      expect(startBtn, findsOneWidget);

      await tester.tap(startBtn);
      await tester.pump();

      expect(testNav.didNavigateToKycDocument, true);
    });

    testWidgets('renders verified state when status is verified',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = MockKycRepository(initialStatus: KycReviewStatus.verified);

      await tester.pumpWidget(buildTestWidget(repository: repo));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Identity Verified'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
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
      expect(find.byType(KycHeroSection), findsOneWidget);
    });
  });
}

class _SpyKycExternalLinkService implements ExternalLinkService {
  final List<String> openedUrls = <String>[];

  @override
  Future<bool> callHelpline() async => true;

  @override
  Future<bool> emailSupport({String? subject}) async => true;

  @override
  Future<bool> openUrl(String url) async {
    openedUrls.add(url);
    return true;
  }
}
