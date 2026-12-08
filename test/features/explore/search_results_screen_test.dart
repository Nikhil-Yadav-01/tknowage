import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/core/voice/voice_search_service.dart';
import 'package:tknowage/features/explore/data/repositories/explore_repository_provider.dart';
import 'package:tknowage/features/explore/data/repositories/mock_explore_repository.dart';
import 'package:tknowage/features/explore/domain/models/explore_affordable_book.dart';
import 'package:tknowage/features/explore/domain/models/explore_book.dart';
import 'package:tknowage/features/explore/domain/models/explore_cafe_item.dart';
import 'package:tknowage/features/explore/domain/models/explore_feed_data.dart';
import 'package:tknowage/features/explore/domain/models/explore_filter.dart';
import 'package:tknowage/features/explore/domain/repositories/explore_repository.dart';
import 'package:tknowage/features/explore/presentation/search_results_screen.dart';
import 'package:tknowage/features/explore/presentation/widgets/advanced_filter_sheet.dart';
import 'package:tknowage/features/explore/presentation/widgets/search_book_card.dart';
import 'package:tknowage/features/explore/presentation/widgets/search_empty_state.dart';
import 'package:tknowage/features/explore/presentation/widgets/search_loading_skeleton.dart';
import 'package:tknowage/shared/presentation/components/error_view.dart';

class DelayedSearchExploreRepository implements ExploreRepository {
  final Completer<List<SearchBookItem>> completer =
      Completer<List<SearchBookItem>>();

  @override
  Future<List<SearchBookItem>> getSearchBooks({
    String? query,
    ExploreFilter? filter,
  }) =>
      completer.future;

  @override
  Future<SearchBookItem> toggleSearchFavorite(String bookId) async =>
      throw UnimplementedError();

  @override
  Future<ExploreFeedData> getExploreFeed({
    String? category,
    ExploreFilter? filter,
  }) async =>
      throw UnimplementedError();

  @override
  Future<List<ExploreBook>> getTrendingBooks({String? category}) async => [];

  @override
  Future<List<CafeItem>> getPartnerCafes() async => [];

  @override
  Future<List<AffordableBook>> getAffordableBooks({String? category}) async =>
      [];
}

class FailingSearchExploreRepository implements ExploreRepository {
  int callCount = 0;
  bool shouldSucceed = false;

  @override
  Future<List<SearchBookItem>> getSearchBooks({
    String? query,
    ExploreFilter? filter,
  }) async {
    callCount++;
    if (!shouldSucceed) {
      throw const NetworkFailure('Failed to connect to search service.');
    }
    return MockExploreRepository.allSearchBooks;
  }

  @override
  Future<SearchBookItem> toggleSearchFavorite(String bookId) async =>
      MockExploreRepository.allSearchBooks.first;

  @override
  Future<ExploreFeedData> getExploreFeed({
    String? category,
    ExploreFilter? filter,
  }) async =>
      throw UnimplementedError();

  @override
  Future<List<ExploreBook>> getTrendingBooks({String? category}) async => [];

  @override
  Future<List<CafeItem>> getPartnerCafes() async => [];

  @override
  Future<List<AffordableBook>> getAffordableBooks({String? category}) async =>
      [];
}

Widget createSearchResultsScreenTestApp({
  required ExploreRepository repository,
  String initialQuery = '',
  List<SearchBookItem> books = const [],
  List<SearchFilterChipData> activeFilters = const [],
}) {
  return ProviderScope(
    overrides: [
      exploreRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: SearchResultsScreen(
        initialQuery: initialQuery,
        books: books,
        activeFilters: activeFilters,
      ),
    ),
  );
}

void main() {
  setUpAll(() {
    HttpOverrides.global = null;
  });

  group('SearchResultsScreen Widget Tests', () {
    testWidgets('renders loading skeleton when state is loading',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final delayedRepo = DelayedSearchExploreRepository();

      await tester.pumpWidget(
        createSearchResultsScreenTestApp(
          repository: delayedRepo,
          initialQuery: 'Atomic',
        ),
      );
      await tester.pump();

      expect(find.byType(SearchLoadingSkeleton), findsOneWidget);

      // Complete to avoid pending timers
      delayedRepo.completer.complete(const []);
      await tester.pumpAndSettle();
    });

    testWidgets('renders full search results when query matches books',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const repo = MockExploreRepository();

      await tester.pumpWidget(
        createSearchResultsScreenTestApp(
          repository: repo,
          initialQuery: 'Atomic',
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(SearchBookCard), findsOneWidget);
      expect(find.text('Atomic Habits'), findsOneWidget);
      expect(find.text('James Clear'), findsOneWidget);
      expect(find.text('FOUND 1 RESULTS'), findsOneWidget);
    });

    testWidgets('renders empty search state when query has no matching books',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const repo = MockExploreRepository();

      await tester.pumpWidget(
        createSearchResultsScreenTestApp(
          repository: repo,
          initialQuery: 'NonExistentBookXYZ',
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(SearchEmptyState), findsOneWidget);
      expect(find.text('No books found'), findsOneWidget);
      expect(find.text('Try changing your search or filters.'), findsOneWidget);
    });

    testWidgets('renders error view on failure, and recovers when retry tapped',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final failingRepo = FailingSearchExploreRepository();

      await tester.pumpWidget(
        createSearchResultsScreenTestApp(
          repository: failingRepo,
          initialQuery: 'Atomic',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsOneWidget);

      // Now allow it to succeed and tap Try Again
      failingRepo.shouldSucceed = true;
      final retryButton = find.text('Try Again');
      expect(retryButton, findsOneWidget);
      await tester.tap(retryButton);

      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsNothing);
      expect(find.byType(SearchBookCard), findsWidgets);
    });

    testWidgets('renders active filter chips and handles removal',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const repo = MockExploreRepository();
      const chip = SearchFilterChipData(id: 'c1', label: 'Under ₹20/day');

      await tester.pumpWidget(
        createSearchResultsScreenTestApp(
          repository: repo,
          initialQuery: 'Atomic',
          activeFilters: const [chip],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Under ₹20/day'), findsOneWidget);
    });

    testWidgets('tapping filter button in header opens AdvancedFilterSheet',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const repo = MockExploreRepository();

      await tester.pumpWidget(
        createSearchResultsScreenTestApp(
          repository: repo,
          initialQuery: 'Atomic',
        ),
      );
      await tester.pumpAndSettle();

      final filterButton = find.byIcon(Icons.tune_rounded);
      expect(filterButton, findsOneWidget);

      await tester.tap(filterButton);
      await tester.pumpAndSettle();

      expect(find.byType(AdvancedFilterSheet), findsOneWidget);
      expect(find.text('Filters'), findsOneWidget);
    });

    testWidgets(
        'tapping Change Filters in SearchEmptyState opens AdvancedFilterSheet',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const repo = MockExploreRepository();

      await tester.pumpWidget(
        createSearchResultsScreenTestApp(
          repository: repo,
          initialQuery: 'NonExistentBookXYZ',
        ),
      );
      await tester.pumpAndSettle();

      final changeFiltersButton = find.text('Change Filters');
      expect(changeFiltersButton, findsOneWidget);

      await tester.tap(changeFiltersButton);
      await tester.pumpAndSettle();

      expect(find.byType(AdvancedFilterSheet), findsOneWidget);
      expect(find.text('Filters'), findsOneWidget);
    });

    testWidgets(
        'shows error snackbar and keeps search results visible when favorite toggle fails',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createSearchResultsScreenTestApp(
          repository: _FailingFavoriteSearchRepository(),
          initialQuery: 'Atomic',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SearchBookCard), findsOneWidget);

      await tester.tap(find.byIcon(Icons.favorite_rounded).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(SearchBookCard), findsOneWidget);
      expect(find.byType(ErrorView), findsNothing);
      expect(
        find.text('Please log in to save books to your wishlist.'),
        findsOneWidget,
      );
    });

    testWidgets('tapping mic in header voice-searches and updates results',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            exploreRepositoryProvider.overrideWithValue(
              const MockExploreRepository(),
            ),
            voiceSearchServiceProvider.overrideWithValue(
              _SearchResultsVoiceService('Clean Code'),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const SearchResultsScreen(initialQuery: 'Atomic'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Atomic Habits'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.mic_none_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Clean Code'), findsWidgets);
      expect(find.text('Atomic Habits'), findsNothing);
    });
  });
}

class _SearchResultsVoiceService implements VoiceSearchService {
  final String query;
  const _SearchResultsVoiceService(this.query);

  @override
  Future<VoiceSearchAvailability> initialize() async =>
      VoiceSearchAvailability.ready;

  @override
  Future<void> startListening({
    required void Function(VoiceListenEvent event) onEvent,
    Duration listenFor = const Duration(seconds: 15),
    Duration pauseFor = const Duration(seconds: 3),
  }) async {
    onEvent(
      VoiceListenEvent(
        status: VoiceListenStatus.completed,
        transcript: query,
      ),
    );
  }

  @override
  Future<void> stopListening() async {}

  @override
  Future<void> cancelListening() async {}
}

class _FailingFavoriteSearchRepository extends MockExploreRepository {
  @override
  Future<SearchBookItem> toggleSearchFavorite(String bookId) async {
    throw const ServerFailure(
      'Please log in to save books to your wishlist.',
      401,
    );
  }
}
