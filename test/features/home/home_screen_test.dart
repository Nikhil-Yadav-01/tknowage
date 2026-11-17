import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/home/data/repositories/home_repository_provider.dart';
import 'package:tknowage/features/home/data/repositories/mock_home_repository.dart';
import 'package:tknowage/features/home/domain/models/home_feed_data.dart';
import 'package:tknowage/features/home/domain/repositories/home_repository.dart';
import 'package:tknowage/features/home/presentation/home_screen.dart';
import 'package:tknowage/features/home/presentation/widgets/home_dashboard_section.dart';
import 'package:tknowage/features/home/presentation/widgets/home_loading_skeleton.dart';
import 'package:tknowage/features/home/presentation/widgets/trending_books_section.dart';
import 'package:tknowage/shared/presentation/components/empty_view.dart';
import 'package:tknowage/shared/presentation/components/error_view.dart';

class DelayedHomeRepository implements HomeRepository {
  final Completer<HomeFeedData> completer = Completer<HomeFeedData>();

  @override
  Future<HomeFeedData> getHomeFeed() => completer.future;

  @override
  Future<void> toggleFavoriteTrending(int index) async {}
}

class FailingHomeRepository implements HomeRepository {
  int callCount = 0;
  bool shouldSucceed = false;

  @override
  Future<HomeFeedData> getHomeFeed() async {
    callCount++;
    if (!shouldSucceed) {
      throw const SocketException('Network connection unavailable');
    }
    return MockHomeRepository(latency: Duration.zero).getHomeFeed();
  }

  @override
  Future<void> toggleFavoriteTrending(int index) async {}
}

Widget createHomeScreenTestApp({
  required HomeRepository repository,
}) {
  return ProviderScope(
    overrides: [
      homeRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: const HomeScreen(),
    ),
  );
}

void main() {
  setUpAll(() {
    // Prevent unhandled HTTP exceptions during image downloads in widget tests
    HttpOverrides.global = null;
  });

  group('HomeScreen Widget Tests', () {
    testWidgets('renders loading skeleton when state is loading', (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final delayedRepo = DelayedHomeRepository();

      await tester.pumpWidget(
        createHomeScreenTestApp(repository: delayedRepo),
      );

      // Initial frame should show loading skeleton
      await tester.pump();
      expect(find.byType(HomeLoadingSkeleton), findsOneWidget);

      // Settle background network image timers before test finishes
      delayedRepo.completer.complete(
        const HomeFeedData(
          dashboardItems: [],
          trendingBooks: [],
          partnerCafes: [],
          affordableBooks: [],
          communityBooks: [],
          favoriteTrendingIndices: {},
        ),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('renders error view with retry button on failure, retry recovers', (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final failingRepo = FailingHomeRepository();

      await tester.pumpWidget(
        createHomeScreenTestApp(repository: failingRepo),
      );

      // Allow future to reject
      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);
      expect(find.text('Read Downloaded Books'), findsOneWidget);
      expect(failingRepo.callCount, 1);

      // Tap Read Downloaded Books to verify SnackBar
      await tester.tap(find.text('Read Downloaded Books'));
      await tester.pump();
      expect(find.byType(SnackBar), findsOneWidget);

      // Now set to succeed and tap Try Again
      failingRepo.shouldSucceed = true;
      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();

      // ErrorView is gone and dashboard items are rendered
      expect(find.byType(ErrorView), findsNothing);
      expect(find.byType(HomeDashboardSection), findsOneWidget);
      expect(failingRepo.callCount, 2);
    });

    testWidgets('renders full home feed content on data arrival', (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final mockRepo = MockHomeRepository(latency: Duration.zero);

      await tester.pumpWidget(
        createHomeScreenTestApp(repository: mockRepo),
      );

      await tester.pumpAndSettle();

      // Header info
      expect(find.text('Namaste, Alex'), findsOneWidget);
      expect(find.text('Koramangala, Bangalore'), findsOneWidget);

      // Sections
      expect(find.byType(HomeDashboardSection), findsOneWidget);
      expect(find.byType(TrendingBooksSection), findsOneWidget);
      expect(find.text('Books Rented'), findsOneWidget);
      expect(find.text('The Coffee Cup'), findsOneWidget);
    });

    testWidgets('renders empty view when feed data is empty', (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final emptyRepo = MockHomeRepository(
        latency: Duration.zero,
        scenario: MockScenario.forceEmpty,
      );

      await tester.pumpWidget(
        createHomeScreenTestApp(repository: emptyRepo),
      );

      await tester.pumpAndSettle();

      expect(find.byType(EmptyView), findsOneWidget);
    });
  });
}
