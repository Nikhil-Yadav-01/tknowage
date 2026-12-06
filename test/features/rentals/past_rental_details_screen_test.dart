import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/auth/domain/models/auth_session.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:tknowage/features/rentals/data/repositories/mock_rentals_repository.dart';
import 'package:tknowage/features/rentals/data/repositories/rentals_repository_provider.dart';
import 'package:tknowage/features/rentals/domain/repositories/rentals_repository.dart';
import 'package:tknowage/features/rentals/presentation/past_rental_details_screen.dart';
import 'package:tknowage/features/rentals/presentation/widgets/past_rental_book_hero.dart';
import 'package:tknowage/features/rentals/presentation/widgets/past_rental_cafe_details.dart';
import 'package:tknowage/features/rentals/presentation/widgets/past_rental_loading_skeleton.dart';
import 'package:tknowage/features/rentals/presentation/widgets/past_rental_payment_summary.dart';
import 'package:tknowage/features/rentals/presentation/widgets/past_rental_timeline_card.dart';
import 'package:tknowage/shared/presentation/components/error_view.dart';

class DelayedPastRentalsRepository extends MockRentalsRepository {
  final Completer<PastRentalDetails> completer =
      Completer<PastRentalDetails>();

  @override
  Future<PastRentalDetails> getPastRentalDetails({
    String? rentalId,
    String? bookTitle,
  }) =>
      completer.future;
}

class FailingPastRentalsRepository extends MockRentalsRepository {
  bool shouldSucceed = false;

  @override
  Future<PastRentalDetails> getPastRentalDetails({
    String? rentalId,
    String? bookTitle,
  }) async {
    if (!shouldSucceed) {
      throw const ServerFailure('Could not load past rental details.');
    }
    return super.getPastRentalDetails(
      rentalId: rentalId,
      bookTitle: bookTitle,
    );
  }
}

class _TestVerifiedSessionNotifier extends AuthSessionNotifier {
  @override
  AuthSession build() => const AuthSession(
        user: AuthUser(
          id: 'u_verified',
          name: 'Verified Renter',
          email: 'renter@example.com',
          phoneNumber: '9876543210',
          token: 'jwt_verified',
          isPhoneVerified: true,
          isKycVerified: true,
        ),
        isGuest: false,
      );
}

Widget createPastRentalDetailsScreenTestApp({
  required RentalsRepository repository,
  String bookTitle = 'The Psychology of Money',
}) {
  return ProviderScope(
    overrides: [
      authSessionProvider.overrideWith(_TestVerifiedSessionNotifier.new),
      rentalsRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: PastRentalDetailsScreen(bookTitle: bookTitle),
    ),
  );
}

void main() {
  setUpAll(() {
    HttpOverrides.global = null;
  });

  group('PastRentalDetailsScreen Widget Tests', () {
    testWidgets('renders loading skeleton when state is loading',
        (tester) async {
      tester.view.physicalSize = const Size(850, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final delayedRepo = DelayedPastRentalsRepository();

      await tester.pumpWidget(
        createPastRentalDetailsScreenTestApp(repository: delayedRepo),
      );
      await tester.pump();

      expect(find.byType(PastRentalLoadingSkeleton), findsOneWidget);

      delayedRepo.completer.complete(
        const MockRentalsRepository().getPastRentalDetails(),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('renders full past rental details cards on data arrival',
        (tester) async {
      tester.view.physicalSize = const Size(850, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const repo = MockRentalsRepository();

      await tester.pumpWidget(
        createPastRentalDetailsScreenTestApp(repository: repo),
      );
      await tester.pumpAndSettle();

      expect(find.byType(PastRentalBookHero), findsOneWidget);
      expect(find.byType(PastRentalTimelineCard), findsOneWidget);
      expect(find.byType(PastRentalPaymentSummary), findsOneWidget);
      expect(find.byType(PastRentalCafeDetails), findsOneWidget);

      expect(find.text('The Psychology of Money'), findsWidgets);
      expect(find.text('Morgan Housel'), findsWidgets);
      expect(find.text('Blue Tokai Coffee Roasters'), findsWidgets);
      expect(find.text('PAYMENT SUMMARY'), findsOneWidget);
      expect(find.text('TIMELINE'), findsOneWidget);
    });

    testWidgets('renders error view and recovers on retry', (tester) async {
      tester.view.physicalSize = const Size(850, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final failingRepo = FailingPastRentalsRepository();

      await tester.pumpWidget(
        createPastRentalDetailsScreenTestApp(repository: failingRepo),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text('Could not load past rental details.'), findsOneWidget);

      // Now set repo to succeed and tap retry
      failingRepo.shouldSucceed = true;
      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();

      expect(find.byType(PastRentalBookHero), findsOneWidget);
      expect(find.byType(PastRentalPaymentSummary), findsOneWidget);
    });

    testWidgets('opens review dialog, selects rating, and submits review',
        (tester) async {
      tester.view.physicalSize = const Size(850, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const repo = MockRentalsRepository();

      await tester.pumpWidget(
        createPastRentalDetailsScreenTestApp(repository: repo),
      );
      await tester.pumpAndSettle();

      final reviewButton = find.text('Rate & Review');
      expect(reviewButton, findsOneWidget);

      await tester.tap(reviewButton);
      await tester.pumpAndSettle();

      // Verify dialog is visible
      expect(find.text('Submit'), findsOneWidget);

      // Tap 5th star
      final starButtons = find.byType(IconButton);
      expect(starButtons, findsWidgets);
      await tester.tap(starButtons.at(4));
      await tester.pump();

      // Submit review
      await tester.tap(find.text('Submit'));
      await tester.pump();

      expect(find.text('Thank you for your review'), findsOneWidget);
    });

    testWidgets('triggers rent again button and displays success snackbar',
        (tester) async {
      tester.view.physicalSize = const Size(850, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const repo = MockRentalsRepository();

      await tester.pumpWidget(
        createPastRentalDetailsScreenTestApp(repository: repo),
      );
      await tester.pumpAndSettle();

      final rentAgainButton = find.text('Rent Again');
      expect(rentAgainButton, findsOneWidget);

      await tester.tap(rentAgainButton);
      await tester.pump();

      expect(
        find.text('The Psychology of Money selected for rent again'),
        findsOneWidget,
      );
    });
  });
}
