import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/location/map_launcher.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/core/voice/voice_search_service.dart';
import 'package:tknowage/features/explore/presentation/widgets/search_models.dart';
import 'package:tknowage/features/explore/data/repositories/explore_repository_provider.dart';
import 'package:tknowage/features/explore/data/repositories/mock_explore_repository.dart';
import 'package:tknowage/features/explore/domain/models/explore_affordable_book.dart';
import 'package:tknowage/features/explore/domain/models/explore_book.dart';
import 'package:tknowage/features/explore/domain/models/explore_cafe_item.dart';
import 'package:tknowage/features/explore/domain/models/explore_feed_data.dart';
import 'package:tknowage/features/explore/domain/models/explore_filter.dart';
import 'package:tknowage/features/explore/domain/repositories/explore_repository.dart';
import 'package:tknowage/features/explore/presentation/explore_screen.dart';
import 'package:tknowage/features/explore/presentation/widgets/explore_affordable_section.dart';
import 'package:tknowage/features/explore/presentation/widgets/explore_category_chips.dart';
import 'package:tknowage/features/explore/presentation/widgets/explore_loading_skeleton.dart';
import 'package:tknowage/features/explore/presentation/widgets/explore_partner_cafes_section.dart';
import 'package:tknowage/features/explore/presentation/widgets/explore_search_section.dart';
import 'package:tknowage/features/explore/presentation/widgets/explore_trending_section.dart';
import 'package:tknowage/shared/presentation/components/empty_view.dart';
import 'package:tknowage/shared/presentation/components/error_view.dart';

class DelayedExploreRepository implements ExploreRepository {
  final Completer<ExploreFeedData> completer = Completer<ExploreFeedData>();

  @override
  Future<ExploreFeedData> getExploreFeed({
    String? category,
    ExploreFilter? filter,
  }) => completer.future;

  @override
  Future<List<ExploreBook>> getTrendingBooks({String? category}) async => [];

  @override
  Future<List<CafeItem>> getPartnerCafes() async => [];

  @override
  Future<List<AffordableBook>> getAffordableBooks({String? category}) async =>
      [];

  @override
  Future<List<SearchBookItem>> getSearchBooks({
    String? query,
    ExploreFilter? filter,
  }) async => [];

  @override
  Future<SearchBookItem> toggleSearchFavorite(String bookId) async =>
      throw UnimplementedError();
}

class FailingExploreRepository implements ExploreRepository {
  int callCount = 0;
  bool shouldSucceed = false;

  @override
  Future<ExploreFeedData> getExploreFeed({
    String? category,
    ExploreFilter? filter,
  }) async {
    callCount++;
    if (!shouldSucceed) {
      throw const SocketException('Network connection unavailable');
    }
    return const MockExploreRepository().getExploreFeed(
      category: category,
      filter: filter,
    );
  }

  @override
  Future<List<ExploreBook>> getTrendingBooks({String? category}) async => [];

  @override
  Future<List<CafeItem>> getPartnerCafes() async => [];

  @override
  Future<List<AffordableBook>> getAffordableBooks({String? category}) async =>
      [];

  @override
  Future<List<SearchBookItem>> getSearchBooks({
    String? query,
    ExploreFilter? filter,
  }) async => [];

  @override
  Future<SearchBookItem> toggleSearchFavorite(String bookId) async =>
      throw UnimplementedError();
}

Widget createExploreScreenTestApp({
  required ExploreRepository repository,
}) {
  return ProviderScope(
    overrides: [
      exploreRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: const ExploreScreen(),
    ),
  );
}

void main() {
  setUpAll(() {
    HttpOverrides.global = null;
  });

  group('ExploreScreen Widget Tests', () {
    testWidgets('renders loading skeleton when state is loading', (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final delayedRepo = DelayedExploreRepository();

      await tester.pumpWidget(
        createExploreScreenTestApp(repository: delayedRepo),
      );

      // Initial frame must show skeleton
      await tester.pump();
      expect(find.byType(ExploreLoadingSkeleton), findsOneWidget);

      // Complete to settle timers
      delayedRepo.completer.complete(
        const ExploreFeedData(
          trendingBooks: [],
          partnerCafes: [],
          affordableBooks: [],
          categories: ['All'],
          selectedCategory: 'All',
          searchBooks: [],
        ),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('renders full explore feed on data state', (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createExploreScreenTestApp(repository: const MockExploreRepository()),
      );

      await tester.pumpAndSettle();

      expect(find.byType(ExploreSearchSection), findsOneWidget);
      expect(find.byType(ExploreCategoryChips), findsOneWidget);
      expect(find.byType(ExploreTrendingSection), findsOneWidget);
      expect(find.byType(ExplorePartnerCafesSection), findsOneWidget);
      expect(find.byType(ExploreAffordableSection), findsOneWidget);

      expect(find.text('Trending Near You'), findsOneWidget);
      expect(find.text('Partner Book Caf\u00E9s'), findsOneWidget);
      expect(find.text('Fiction'), findsOneWidget);
    });

    testWidgets(
        'renders error view on failure, and recovers when retry tapped',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final failingRepo = FailingExploreRepository();

      await tester.pumpWidget(
        createExploreScreenTestApp(repository: failingRepo),
      );

      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);
      expect(failingRepo.callCount, 1);

      // Set to succeed and tap retry
      failingRepo.shouldSucceed = true;
      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsNothing);
      expect(find.byType(ExploreTrendingSection), findsOneWidget);
      expect(failingRepo.callCount, 2);
    });

    testWidgets('renders empty view when feed is empty', (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createExploreScreenTestApp(
          repository: const MockExploreRepository(returnEmpty: true),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(EmptyView), findsOneWidget);
    });

    testWidgets('tapping category chip triggers category selection',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createExploreScreenTestApp(repository: const MockExploreRepository()),
      );

      await tester.pumpAndSettle();

      // Tap Fiction chip
      await tester.tap(find.text('Fiction'));
      await tester.pumpAndSettle();

      // Verify choice chip is selected
      final chip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, 'Fiction'),
      );
      expect(chip.selected, true);
    });

    testWidgets('tapping partner cafe direction button launches external maps or warns if missing',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      Uri? launchedUri;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            exploreRepositoryProvider.overrideWithValue(
              const MockExploreRepository(),
            ),
            mapLauncherProvider.overrideWithValue(
              UrlLauncherMapLauncher(
                launchOverride: (uri, _) async {
                  launchedUri = uri;
                  return true;
                },
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ExploreScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final dirBtn = find.byIcon(Icons.directions_rounded).first;
      await tester.ensureVisible(dirBtn);
      await tester.tap(dirBtn);
      await tester.pump();

      expect(launchedUri, isNotNull);
      expect(launchedUri.toString(), contains('12.935200'));
      expect(launchedUri.toString(), contains('77.624500'));
    });

    testWidgets(
        'renders inline filtered empty state and keeps category chips visible when non-All category has 0 books',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createExploreScreenTestApp(repository: _EmptyCategoryExploreRepository()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Manga'));
      await tester.pumpAndSettle();

      expect(find.byType(ExploreCategoryChips), findsOneWidget);
      expect(find.text('No matching books found'), findsOneWidget);
      expect(find.text('Reset Filters'), findsOneWidget);

      await tester.tap(find.text('Reset Filters'));
      await tester.pumpAndSettle();

      expect(find.text('Trending Near You'), findsOneWidget);
    });

    testWidgets('tapping mic opens VoiceSearchSheet and searches spoken query',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final testNav = _TestExploreNavigationService();
      final prevNav = AppNavigator.service;
      AppNavigator.service = testNav;
      addTearDown(() => AppNavigator.service = prevNav);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            exploreRepositoryProvider.overrideWithValue(
              const MockExploreRepository(),
            ),
            voiceSearchServiceProvider.overrideWithValue(
              _ExploreVoiceSearchService('Deep Work'),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ExploreScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.mic_none_rounded));
      await tester.pumpAndSettle();

      expect(testNav.lastSearchQuery, 'Deep Work');
    });
  });
}

class _TestExploreNavigationService extends Fake
    implements AppNavigationService {
  String? lastSearchQuery;

  @override
  void toSearchResults(
    BuildContext context, {
    required String initialQuery,
    List<SearchBookItem> books = const [],
    List<SearchFilterChipData> activeFilters = const [],
  }) {
    lastSearchQuery = initialQuery;
  }
}

class _ExploreVoiceSearchService implements VoiceSearchService {
  final String query;
  const _ExploreVoiceSearchService(this.query);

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

class _EmptyCategoryExploreRepository extends MockExploreRepository {
  @override
  Future<ExploreFeedData> getExploreFeed({
    String? category,
    ExploreFilter? filter,
  }) async {
    if (category != null && category != 'All') {
      return ExploreFeedData(
        trendingBooks: const [],
        partnerCafes: const [],
        affordableBooks: const [],
        categories: MockExploreRepository.defaultCategories,
        selectedCategory: category,
        searchBooks: const [],
        activeFilter: filter,
      );
    }
    return super.getExploreFeed(category: category, filter: filter);
  }
}
