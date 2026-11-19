import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/rentals/data/repositories/mock_rentals_repository.dart';
import 'package:tknowage/features/rentals/data/repositories/rentals_repository_provider.dart';
import 'package:tknowage/features/rentals/domain/models/active_rental_details.dart';
import 'package:tknowage/features/rentals/domain/repositories/rentals_repository.dart';
import 'package:tknowage/features/rentals/presentation/rental_history_screen.dart';
import 'package:tknowage/features/rentals/presentation/widgets/rental_history_card.dart';
import 'package:tknowage/features/rentals/presentation/widgets/rental_loading_skeleton.dart';
import 'package:tknowage/shared/presentation/components/empty_view.dart';
import 'package:tknowage/shared/presentation/components/error_view.dart';

class DelayedRentalsRepository implements RentalsRepository {
  final Completer<RentalHistoryFeedData> completer =
      Completer<RentalHistoryFeedData>();

  @override
  Future<RentalHistoryFeedData> getRentalHistory({
    String? filter,
    String? query,
  }) =>
      completer.future;

  @override
  Future<List<RentalHistoryItem>> getRentals() async => [];

  @override
  Future<ActiveRentalDetails> getActiveRentalDetails({String? rentalId}) async =>
      const MockRentalsRepository().getActiveRentalDetails();
}

class FailingRentalsRepository implements RentalsRepository {
  bool shouldSucceed = false;

  @override
  Future<ActiveRentalDetails> getActiveRentalDetails({String? rentalId}) async =>
      const MockRentalsRepository().getActiveRentalDetails();

  @override
  Future<RentalHistoryFeedData> getRentalHistory({
    String? filter,
    String? query,
  }) async {
    if (!shouldSucceed) {
      throw const ServerFailure('Service temporarily unavailable.');
    }
    return const MockRentalsRepository().getRentalHistory(
      filter: filter,
      query: query,
    );
  }

  @override
  Future<List<RentalHistoryItem>> getRentals() async => [];
}

Widget createRentalHistoryScreenTestApp({
  required RentalsRepository repository,
}) {
  return ProviderScope(
    overrides: [
      rentalsRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: const RentalHistoryScreen(),
    ),
  );
}

void main() {
  setUpAll(() {
    HttpOverrides.global = null;
  });

  group('RentalHistoryScreen Widget Tests', () {
    testWidgets('renders loading skeleton when state is loading',
        (tester) async {
      tester.view.physicalSize = const Size(850, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final delayedRepo = DelayedRentalsRepository();

      await tester.pumpWidget(
        createRentalHistoryScreenTestApp(repository: delayedRepo),
      );
      await tester.pump();

      expect(find.byType(RentalLoadingSkeleton), findsOneWidget);

      delayedRepo.completer.complete(
        const RentalHistoryFeedData(rentals: []),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('renders full rental history cards on data arrival',
        (tester) async {
      tester.view.physicalSize = const Size(850, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const repo = MockRentalsRepository();

      await tester.pumpWidget(
        createRentalHistoryScreenTestApp(repository: repo),
      );
      await tester.pumpAndSettle();

      expect(find.byType(RentalHistoryCard), findsNWidgets(4));
      expect(find.text('Atomic Habits'), findsOneWidget);
      expect(find.text('The Great Gatsby'), findsOneWidget);
      expect(find.text('Dune'), findsOneWidget);
      expect(find.text('Meditations'), findsOneWidget);
    });

    testWidgets('renders empty view when feed is empty', (tester) async {
      tester.view.physicalSize = const Size(850, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const repo = MockRentalsRepository(returnEmpty: true);

      await tester.pumpWidget(
        createRentalHistoryScreenTestApp(repository: repo),
      );
      await tester.pumpAndSettle();

      expect(find.byType(EmptyView), findsOneWidget);
      expect(find.text('No rentals found'), findsOneWidget);
    });

    testWidgets('tapping filter chip filters rentals in UI', (tester) async {
      tester.view.physicalSize = const Size(850, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const repo = MockRentalsRepository();

      await tester.pumpWidget(
        createRentalHistoryScreenTestApp(repository: repo),
      );
      await tester.pumpAndSettle();

      // Tap 'Active' ChoiceChip specifically
      await tester.tap(find.widgetWithText(ChoiceChip, 'Active'));
      await tester.pumpAndSettle();

      expect(find.byType(RentalHistoryCard), findsNWidgets(1));
      expect(find.text('Atomic Habits'), findsOneWidget);
      expect(find.text('The Great Gatsby'), findsNothing);
    });

    testWidgets('renders error view on failure, and recovers when retry tapped',
        (tester) async {
      tester.view.physicalSize = const Size(850, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final failingRepo = FailingRentalsRepository();

      await tester.pumpWidget(
        createRentalHistoryScreenTestApp(repository: failingRepo),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsOneWidget);

      failingRepo.shouldSucceed = true;
      final retryButton = find.text('Try Again');
      expect(retryButton, findsOneWidget);
      await tester.tap(retryButton);

      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsNothing);
      expect(find.byType(RentalHistoryCard), findsNWidgets(4));
    });
  });
}
