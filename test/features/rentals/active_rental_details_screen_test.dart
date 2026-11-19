import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/rentals/data/repositories/mock_rentals_repository.dart';
import 'package:tknowage/features/rentals/data/repositories/rentals_repository_provider.dart';
import 'package:tknowage/features/rentals/domain/models/rental_history_feed_data.dart';
import 'package:tknowage/features/rentals/domain/models/rental_history_item.dart';
import 'package:tknowage/features/rentals/domain/repositories/rentals_repository.dart';
import 'package:tknowage/features/rentals/presentation/active_rental_details_screen.dart';
import 'package:tknowage/features/rentals/presentation/widgets/active_rental_book_header.dart';
import 'package:tknowage/features/rentals/presentation/widgets/active_rental_destination_card.dart';
import 'package:tknowage/features/rentals/presentation/widgets/active_rental_loading_skeleton.dart';
import 'package:tknowage/features/rentals/presentation/widgets/active_rental_logistics_card.dart';
import 'package:tknowage/features/rentals/presentation/widgets/active_rental_payment_card.dart';
import 'package:tknowage/features/rentals/presentation/widgets/active_rental_status_card.dart';
import 'package:tknowage/shared/presentation/components/error_view.dart';

class DelayedActiveRentalsRepository implements RentalsRepository {
  final Completer<ActiveRentalDetails> completer =
      Completer<ActiveRentalDetails>();

  @override
  Future<ActiveRentalDetails> getActiveRentalDetails({String? rentalId}) =>
      completer.future;

  @override
  Future<RentalHistoryFeedData> getRentalHistory({
    String? filter,
    String? query,
  }) async =>
      const RentalHistoryFeedData(rentals: []);

  @override
  Future<List<RentalHistoryItem>> getRentals() async => [];
}

class FailingActiveRentalsRepository implements RentalsRepository {
  bool shouldSucceed = false;

  @override
  Future<ActiveRentalDetails> getActiveRentalDetails({String? rentalId}) async {
    if (!shouldSucceed) {
      throw const ServerFailure('Could not load rental details.');
    }
    return const MockRentalsRepository().getActiveRentalDetails(
      rentalId: rentalId,
    );
  }

  @override
  Future<RentalHistoryFeedData> getRentalHistory({
    String? filter,
    String? query,
  }) async =>
      const RentalHistoryFeedData(rentals: []);

  @override
  Future<List<RentalHistoryItem>> getRentals() async => [];
}

Widget createActiveRentalDetailsScreenTestApp({
  required RentalsRepository repository,
}) {
  return ProviderScope(
    overrides: [
      rentalsRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: const ActiveRentalDetailsScreen(),
    ),
  );
}

void main() {
  setUpAll(() {
    HttpOverrides.global = null;
  });

  group('ActiveRentalDetailsScreen Widget Tests', () {
    testWidgets('renders loading skeleton when state is loading',
        (tester) async {
      tester.view.physicalSize = const Size(850, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final delayedRepo = DelayedActiveRentalsRepository();

      await tester.pumpWidget(
        createActiveRentalDetailsScreenTestApp(repository: delayedRepo),
      );
      await tester.pump();

      expect(find.byType(ActiveRentalLoadingSkeleton), findsOneWidget);

      delayedRepo.completer.complete(
        const MockRentalsRepository().getActiveRentalDetails(),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('renders full active rental details on data arrival',
        (tester) async {
      tester.view.physicalSize = const Size(850, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const repo = MockRentalsRepository();

      await tester.pumpWidget(
        createActiveRentalDetailsScreenTestApp(repository: repo),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ActiveRentalBookHeader), findsOneWidget);
      expect(find.byType(ActiveRentalStatusCard), findsOneWidget);
      expect(find.byType(ActiveRentalDestinationCard), findsOneWidget);
      expect(find.byType(ActiveRentalLogisticsCard), findsOneWidget);
      expect(find.byType(ActiveRentalPaymentCard), findsOneWidget);

      expect(find.text('Atomic Habits'), findsWidgets);
      expect(find.text('James Clear'), findsWidgets);
      expect(find.text('The Coffee Cup Cafe'), findsWidgets);
      expect(find.text('In Progress'), findsOneWidget);
      expect(find.text('Payment Summary'), findsOneWidget);
      expect(find.text('\u00A340.50'), findsWidgets);
    });

    testWidgets('renders error view and recovers on retry', (tester) async {
      tester.view.physicalSize = const Size(850, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final failingRepo = FailingActiveRentalsRepository();

      await tester.pumpWidget(
        createActiveRentalDetailsScreenTestApp(repository: failingRepo),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text('Could not load rental details.'), findsOneWidget);

      // Now set repo to succeed and tap retry
      failingRepo.shouldSucceed = true;
      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();

      expect(find.byType(ActiveRentalBookHeader), findsOneWidget);
      expect(find.byType(ActiveRentalPaymentCard), findsOneWidget);
    });

    testWidgets('copies rental details when share action button is tapped',
        (tester) async {
      tester.view.physicalSize = const Size(850, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final List<MethodCall> methodCalls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform,
              (MethodCall methodCall) async {
        methodCalls.add(methodCall);
        return null;
      });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      const repo = MockRentalsRepository();

      await tester.pumpWidget(
        createActiveRentalDetailsScreenTestApp(repository: repo),
      );
      await tester.pumpAndSettle();

      final shareButton = find.byIcon(Icons.share_outlined);
      expect(shareButton, findsOneWidget);

      await tester.tap(shareButton);
      await tester.pump();

      expect(
        methodCalls.any((call) =>
            call.method == 'Clipboard.setData' &&
            (call.arguments['text'] as String).contains('Atomic Habits')),
        isTrue,
      );
      expect(find.text('Rental details copied'), findsOneWidget);
    });
  });
}
