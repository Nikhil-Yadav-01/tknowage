import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/explore/data/repositories/explore_repository_provider.dart';
import 'package:tknowage/features/explore/data/repositories/mock_explore_repository.dart';
import 'package:tknowage/features/explore/domain/models/explore_filter.dart';
import 'package:tknowage/features/explore/domain/models/search_book_item.dart';
import 'package:tknowage/features/explore/presentation/providers/search_results_controller.dart';

class _FailingFavoriteExploreRepository extends MockExploreRepository {
  @override
  Future<SearchBookItem> toggleSearchFavorite(String bookId) async {
    throw const ServerFailure('Please log in to save books to your wishlist.', 401);
  }
}

void main() {
  group('SearchResultsController Tests', () {
    late ProviderContainer container;
    late MockExploreRepository mockRepository;

    setUp(() {
      MockExploreRepository.resetDynamicBooks();
      mockRepository = const MockExploreRepository();
      container = ProviderContainer(
        overrides: [
          exploreRepositoryProvider.overrideWithValue(mockRepository),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('initial build resolves with matching books for query', () async {
      const query = SearchResultsQuery(query: 'Atomic');
      final feed =
          await container.read(searchResultsControllerProvider(query).future);

      expect(feed.query, 'Atomic');
      expect(feed.books.length, 1);
      expect(feed.books.first.title, 'Atomic Habits');
    });

    test('initial build with initialBooks and empty query retains initial books',
        () async {
      const customBook = SearchBookItem(
        id: 'custom-1',
        listingId: 205,
        title: 'Custom Test Book',
        author: 'Test Author',
        imageUrl: 'https://example.com/cover.jpg',
        rating: 4.5,
        reviewCount: '10',
        rentPrice: 10,
        buyPrice: 199,
        locationName: 'Test Cafe',
        distanceKm: 0.5,
      );

      const query = SearchResultsQuery(
        query: '',
        initialBooks: [customBook],
        initialFilters: [SearchFilterChipData(id: 'f1', label: 'Self-Help')],
      );

      final feed =
          await container.read(searchResultsControllerProvider(query).future);

      expect(feed.books.length, 1);
      expect(feed.books.first.title, 'Custom Test Book');
      expect(feed.activeFilters.length, 1);
      expect(feed.activeFilters.first.label, 'Self-Help');
    });

    test('search updates query and results', () async {
      const query = SearchResultsQuery(query: 'Atomic');
      await container.read(searchResultsControllerProvider(query).future);

      final notifier =
          container.read(searchResultsControllerProvider(query).notifier);
      await notifier.search('Psychology');

      final state =
          container.read(searchResultsControllerProvider(query)).value!;
      expect(state.query, 'Psychology');
      expect(state.books.length, 1);
      expect(state.books.first.title, 'The Psychology of Money');
    });

    test('clearSearch resets query and returns full catalog', () async {
      const query = SearchResultsQuery(query: 'Atomic');
      await container.read(searchResultsControllerProvider(query).future);

      final notifier =
          container.read(searchResultsControllerProvider(query).notifier);
      await notifier.clearSearch();

      final state =
          container.read(searchResultsControllerProvider(query)).value!;
      expect(state.query, '');
      expect(state.books.length, 2);
    });

    test('removeFilter removes filter from activeFilters list', () async {
      const filter1 = SearchFilterChipData(id: '1', label: 'Fiction');
      const filter2 = SearchFilterChipData(id: '2', label: 'Non-Fiction');
      const query = SearchResultsQuery(
        query: 'Atomic',
        initialFilters: [filter1, filter2],
      );

      await container.read(searchResultsControllerProvider(query).future);
      final notifier =
          container.read(searchResultsControllerProvider(query).notifier);

      notifier.removeFilter(filter1);

      final state =
          container.read(searchResultsControllerProvider(query)).value!;
      expect(state.activeFilters.length, 1);
      expect(state.activeFilters.first.id, '2');
    });

    test('applyFilter updates books and activeFilters', () async {
      const query = SearchResultsQuery(query: '');
      await container.read(searchResultsControllerProvider(query).future);

      final notifier =
          container.read(searchResultsControllerProvider(query).notifier);
      await notifier.applyFilter(
        const ExploreFilter(maxPrice: 20),
        const [SearchFilterChipData(id: 'price', label: '< ₹20/day')],
      );

      final state =
          container.read(searchResultsControllerProvider(query)).value!;
      expect(state.activeFilters.length, 1);
      expect(state.activeFilters.first.label, '< ₹20/day');
    });

    test('toggleFavorite updates favorite state optimistically', () async {
      const query = SearchResultsQuery(query: '');
      await container.read(searchResultsControllerProvider(query).future);

      final notifier =
          container.read(searchResultsControllerProvider(query).notifier);
      final err = await notifier.toggleFavorite('psychology-money');

      expect(err, isNull);
      final state =
          container.read(searchResultsControllerProvider(query)).value!;
      final book =
          state.books.firstWhere((b) => b.id == 'psychology-money');
      expect(book.isFavorite, true);
    });

    test('toggleFavorite rolls back and returns error message on failure without replacing list with AsyncError', () async {
      final failFavContainer = ProviderContainer(
        overrides: [
          exploreRepositoryProvider.overrideWithValue(
            _FailingFavoriteExploreRepository(),
          ),
        ],
      );
      addTearDown(failFavContainer.dispose);

      const query = SearchResultsQuery(query: '');
      await failFavContainer.read(searchResultsControllerProvider(query).future);

      final notifier =
          failFavContainer.read(searchResultsControllerProvider(query).notifier);
      final err = await notifier.toggleFavorite('psychology-money');

      expect(err, isNotNull);
      final state =
          failFavContainer.read(searchResultsControllerProvider(query));
      expect(state, isA<AsyncData<SearchResultsFeedData>>());
      final book = state.value!.books
          .firstWhere((b) => b.id == 'psychology-money');
      expect(book.isFavorite, false);
    });

    test('initialFilters are applied on initial build and removeFilter triggers updated fetch', () async {
      const query = SearchResultsQuery(
        query: '',
        initialFilters: [
          SearchFilterChipData(id: 'price', label: '< ₹13/day'),
          SearchFilterChipData(id: 'service', label: 'Rent'),
        ],
      );

      final sub = container.listen(
        searchResultsControllerProvider(query),
        (_, _) {},
      );
      addTearDown(sub.close);

      final feed = await container
          .read(searchResultsControllerProvider(query).future);
      // Only 'The Psychology of Money' has rentPrice=12 <= 13 (Atomic Habits is 15)
      expect(feed.books.length, 1);
      expect(feed.books.first.title, 'The Psychology of Money');

      final notifier =
          container.read(searchResultsControllerProvider(query).notifier);
      notifier.removeFilter(const SearchFilterChipData(id: 'price', label: '< ₹13/day'));
      // Allow background re-fetch to settle
      await Future<void>.delayed(Duration.zero);

      final updated =
          container.read(searchResultsControllerProvider(query)).value!;
      expect(updated.activeFilters.length, 1);
      expect(updated.books.length, 2);
    });

    test('transitions to AsyncError when repository throws on search',
        () async {
      final failingContainer = ProviderContainer(
        overrides: [
          exploreRepositoryProvider.overrideWithValue(
            const MockExploreRepository(shouldThrow: true),
          ),
        ],
      );
      addTearDown(failingContainer.dispose);

      const query = SearchResultsQuery(query: 'test');
      try {
        await failingContainer
            .read(searchResultsControllerProvider(query).future);
      } catch (_) {
        // Expected to throw
      }
      final state =
          failingContainer.read(searchResultsControllerProvider(query));

      expect(state, isA<AsyncError<dynamic>>());
      expect(state.error, isA<NetworkFailure>());
    });
  });
}
