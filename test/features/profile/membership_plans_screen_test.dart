import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/profile/data/dto/membership_dtos.dart';
import 'package:tknowage/features/profile/data/repositories/membership_repository_provider.dart';
import 'package:tknowage/features/profile/data/repositories/mock_membership_repository.dart';
import 'package:tknowage/features/profile/data/repositories/mock_profile_repository.dart';
import 'package:tknowage/features/profile/data/repositories/profile_repository_provider.dart';
import 'package:tknowage/features/profile/domain/repositories/membership_repository.dart';
import 'package:tknowage/features/profile/presentation/membership_plans_screen.dart';
import 'package:tknowage/features/profile/presentation/widgets/luxury_subscription_dialog.dart';

class _EmptyFeaturesMembershipRepo implements MembershipRepository {
  final bool failOnPurchase;
  int purchaseCalls = 0;

  _EmptyFeaturesMembershipRepo({this.failOnPurchase = false});

  @override
  Future<List<MembershipPlanDto>> getMembershipPlans() async => const [
        MembershipPlanDto(
          planId: 7,
          planName: 'Silver',
          tagLine: 'Starter reader plan',
          price: 199.0,
          billingCycle: 'MONTHLY',
          durationInMonths: 1,
          features: [],
        ),
      ];

  @override
  Future<String> getActiveMembershipTier() async => 'Free';

  @override
  Future<void> purchaseMembership(int planId) async {
    purchaseCalls++;
    if (failOnPurchase) {
      throw const ServerFailure(
        'Membership purchase and plan switching are not available on the server yet.',
        501,
      );
    }
  }
}

Widget createMembershipPlansTestApp({MembershipRepository? membershipRepository}) {
  return ProviderScope(
    overrides: [
      profileRepositoryProvider.overrideWithValue(
        MockProfileRepository(simulatedDelay: Duration.zero),
      ),
      membershipRepositoryProvider.overrideWithValue(
        membershipRepository ?? MockMembershipRepository(),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: const MembershipPlansScreen(),
    ),
  );
}

void main() {
  group('MembershipPlansScreen Widget Tests', () {
    testWidgets('renders all tiered subscription plans with prices and perks', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createMembershipPlansTestApp());
      await tester.pumpAndSettle();

      expect(find.text('Membership'), findsOneWidget);
      expect(find.text('Choose a Reading Plan'), findsOneWidget);
      expect(find.text('Silver Reader'), findsOneWidget);
      expect(find.text('Gold Bibliophile'), findsOneWidget);
      expect(find.text('Platinum Scholar'), findsOneWidget);
      expect(find.text('₹199'), findsOneWidget);
      expect(find.text('₹399'), findsOneWidget);
      expect(find.text('₹699'), findsOneWidget);
      expect(find.text('MOST POPULAR CHOICE'), findsOneWidget);
    });

    testWidgets('tapping Subscribe opens simulated Razorpay payment dialog', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createMembershipPlansTestApp());
      await tester.pumpAndSettle();

      final subscribeButtons = find.text('Subscribe');
      expect(subscribeButtons, findsWidgets);

      await tester.tap(subscribeButtons.first);
      await tester.pumpAndSettle();

      expect(find.byType(LuxurySubscriptionDialog), findsOneWidget);
      expect(find.text('Confirm & Pay'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.byType(LuxurySubscriptionDialog), findsNothing);
    });

    testWidgets('renders empty view when membership repository returns empty list', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createMembershipPlansTestApp(
          membershipRepository: MockMembershipRepository(returnEmpty: true),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No Membership Plans Available'), findsOneWidget);
    });

    testWidgets('shows Free tier and renders tagline fallback when plan features list is empty',
        (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createMembershipPlansTestApp(
          membershipRepository: _EmptyFeaturesMembershipRepo(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Free'), findsOneWidget);
      expect(find.text('Silver'), findsOneWidget);
      expect(find.text('Starter reader plan'), findsOneWidget);
      expect(find.text('Core reader membership benefits included'), findsOneWidget);
    });

    testWidgets('confirming Subscribe invokes purchaseMembership and displays error snackbar on 501',
        (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = _EmptyFeaturesMembershipRepo(failOnPurchase: true);
      await tester.pumpWidget(
        createMembershipPlansTestApp(membershipRepository: repo),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Subscribe').first);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Confirm & Pay'));
      await tester.pumpAndSettle();

      expect(repo.purchaseCalls, 1);
      expect(
        find.text(
          'Membership purchase and plan switching are not available on the server yet.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('shows blocking loading overlay and blocks back while payment is processing',
        (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final completer = Completer<void>();
      final repo = _PendingPurchaseMembershipRepo(completer);
      await tester.pumpWidget(
        createMembershipPlansTestApp(membershipRepository: repo),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Subscribe').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm & Pay'));
      await tester.pump();

      expect(repo.purchaseCalls, 1);
      expect(find.text('Processing payment...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(ModalBarrier), findsWidgets);

      final popScope = tester.widget<PopScope<dynamic>>(
        find.byWidgetPredicate((w) => w is PopScope),
      );
      expect(popScope.canPop, isFalse);

      // Tapping behind the barrier must not trigger a second purchase
      await tester.tapAt(const Offset(500, 800));
      await tester.pump();
      expect(repo.purchaseCalls, 1);

      completer.complete();
      await tester.pumpAndSettle();

      expect(find.text('Processing payment...'), findsNothing);
      final popScopeAfter = tester.widget<PopScope<dynamic>>(
        find.byWidgetPredicate((w) => w is PopScope),
      );
      expect(popScopeAfter.canPop, isTrue);
    });
  });
}

class _PendingPurchaseMembershipRepo extends _EmptyFeaturesMembershipRepo {
  final Completer<void> completer;

  _PendingPurchaseMembershipRepo(this.completer);

  @override
  Future<void> purchaseMembership(int planId) {
    purchaseCalls++;
    return completer.future;
  }
}
