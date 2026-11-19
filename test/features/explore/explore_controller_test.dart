import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/explore/data/repositories/explore_repository_provider.dart';
import 'package:tknowage/features/explore/data/repositories/mock_explore_repository.dart';
import 'package:tknowage/features/explore/domain/models/explore_affordable_book.dart';
import 'package:tknowage/features/explore/domain/models/explore_book.dart';
import 'package:tknowage/features/explore/domain/models/explore_cafe_item.dart';
import 'package:tknowage/features/explore/domain/models/explore_feed_data.dart';
import 'package:tknowage/features/explore/domain/models/explore_filter.dart';
import 'package:tknowage/features/explore/domain/models/search_book_item.dart';
import 'package:tknowage/features/explore/domain/repositories/explore_repository.dart';
import 'package:tknowage/features/explore/presentation/providers/explore_controller.dart';

class FailingExploreRepository implements ExploreRepository {
  @override
  Future<ExploreFeedData> getExploreFeed({
    String? category,
    ExploreFilter? filter,
  }) async {
    throw const ServerFailure('Service unavailable', 503);
  }

  @override
  Future<List<ExploreBook>> getTrendingBooks({String? category}) async {
    throw const ServerFailure('Service unavailable', 503);
  }

  @override
  Future<List<CafeItem>> getPartnerCafes() async {
    throw const ServerFailure('Service unavailable', 503);
  }

  @override
  Future<List<AffordableBook>> getAffordableBooks({String? category}) async {
    throw const ServerFailure('Service unavailable', 503);
  }

  @override
  Future<List<SearchBookItem>> getSearchBooks({
    String? query,
    ExploreFilter? filter,
  }) async {
    throw const ServerFailure('Service unavailable', 503);
  }

  @override
  Future<SearchBookItem> toggleSearchFavorite(String bookId) async {
    throw const ServerFailure('Service unavailable', 503);
  }
}

void main() {
  group('ExploreController Tests', () {
    test('initial build resolves with AsyncData containing feed', () async {
      final container = ProviderContainer(
        overrides: [
          exploreRepositoryProvider.overrideWithValue(
            const MockExploreRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      // Listen to keep provider alive
      container.listen(exploreControllerProvider, (_, _) {});

      final initial = container.read(exploreControllerProvider);
      expect(initial, isA<AsyncLoading<ExploreFeedData>>());

      // Wait for completion
      final data = await container.read(exploreControllerProvider.future);
      expect(data.trendingBooks.length, 3);
      expect(data.partnerCafes.length, 2);
      expect(data.affordableBooks.length, 5);
      expect(data.selectedCategory, 'All');

      final state = container.read(exploreControllerProvider);
      expect(state, isA<AsyncData<ExploreFeedData>>());
    });

    test('selectCategory updates feed to requested category', () async {
      final container = ProviderContainer(
        overrides: [
          exploreRepositoryProvider.overrideWithValue(
            const MockExploreRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.listen(exploreControllerProvider, (_, _) {});
      await container.read(exploreControllerProvider.future);

      // Select category
      await container
          .read(exploreControllerProvider.notifier)
          .selectCategory('Fiction');

      final state = container.read(exploreControllerProvider);
      expect(state, isA<AsyncData<ExploreFeedData>>());
      final data = state.value!;
      expect(data.selectedCategory, 'Fiction');
      expect(container.read(exploreControllerProvider.notifier).selectedCategory, 'Fiction');
    });

    test('applyFilter updates active filter in feed', () async {
      final container = ProviderContainer(
        overrides: [
          exploreRepositoryProvider.overrideWithValue(
            const MockExploreRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.listen(exploreControllerProvider, (_, _) {});
      await container.read(exploreControllerProvider.future);

      const filter = ExploreFilter(
        minPrice: 10,
        maxPrice: 50,
        serviceType: ExploreServiceType.rent,
      );

      await container
          .read(exploreControllerProvider.notifier)
          .applyFilter(filter);

      final state = container.read(exploreControllerProvider);
      expect(state.value?.activeFilter?.minPrice, 10);
      expect(state.value?.activeFilter?.maxPrice, 50);
    });

    test('refresh reloads feed data', () async {
      final container = ProviderContainer(
        overrides: [
          exploreRepositoryProvider.overrideWithValue(
            const MockExploreRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.listen(exploreControllerProvider, (_, _) {});
      await container.read(exploreControllerProvider.future);

      await container.read(exploreControllerProvider.notifier).refresh();

      final state = container.read(exploreControllerProvider);
      expect(state, isA<AsyncData<ExploreFeedData>>());
      expect(state.value?.trendingBooks.length, 3);
    });

    test('transitions to AsyncError when repository throws', () async {
      final container = ProviderContainer(
        overrides: [
          exploreRepositoryProvider.overrideWithValue(
            FailingExploreRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      AsyncValue<ExploreFeedData>? capturedState;
      container.listen(exploreControllerProvider, (_, next) {
        capturedState = next;
      });

      try {
        await container.read(exploreControllerProvider.future);
      } catch (_) {}

      expect(capturedState, isA<AsyncError<ExploreFeedData>>());
      expect(capturedState?.error, isA<ServerFailure>());
    });
  });
}
