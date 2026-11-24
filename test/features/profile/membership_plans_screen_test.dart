import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/profile/data/repositories/membership_repository_provider.dart';
import 'package:tknowage/features/profile/data/repositories/mock_membership_repository.dart';
import 'package:tknowage/features/profile/data/repositories/mock_profile_repository.dart';
import 'package:tknowage/features/profile/data/repositories/profile_repository_provider.dart';
import 'package:tknowage/features/profile/domain/repositories/membership_repository.dart';
import 'package:tknowage/features/profile/presentation/membership_plans_screen.dart';
import 'package:tknowage/features/profile/presentation/widgets/luxury_subscription_dialog.dart';

Widget createMembershipPlansTestApp({MembershipRepository? membershipRepository}) {
  return ProviderScope(
    overrides: [
      profileRepositoryProvider.overrideWithValue(
        MockProfileRepository(simulatedDelay: Duration.zero),
      ),
      if (membershipRepository != null)
        membershipRepositoryProvider.overrideWithValue(membershipRepository),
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
  });
}
