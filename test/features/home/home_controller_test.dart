import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/features/home/data/repositories/home_repository_provider.dart';
import 'package:tknowage/features/home/data/repositories/mock_home_repository.dart';
import 'package:tknowage/features/home/domain/models/home_feed_data.dart';
import 'package:tknowage/features/home/domain/repositories/home_repository.dart';
import 'package:tknowage/features/home/presentation/providers/home_controller.dart';

class FailingHomeRepository implements HomeRepository {
  @override
  Future<HomeFeedData> getHomeFeed() async {
    throw Exception('Failed to load home feed');
  }

  @override
  Future<void> toggleFavoriteTrending(int index) async {
    throw Exception('Failed to toggle favorite');
  }
}

void main() {
  group('HomeController Tests', () {
    test('initial load resolves with AsyncData containing feed', () async {
      final container = ProviderContainer(
        overrides: [
          homeRepositoryProvider.overrideWithValue(
            MockHomeRepository(latency: Duration.zero),
          ),
        ],
      );
      addTearDown(container.dispose);

      // Listen to keep provider alive
      container.listen(homeControllerProvider, (_, _) {});

      final initial = container.read(homeControllerProvider);
      expect(initial, isA<AsyncLoading<HomeFeedData>>());

      // Wait for future to complete
      final data = await container.read(homeControllerProvider.future);
      expect(data.trendingBooks.length, 3);
      expect(data.partnerCafes.length, 2);

      final state = container.read(homeControllerProvider);
      expect(state, isA<AsyncData<HomeFeedData>>());
    });

    test('transitions to AsyncError when repository throws', () async {
      final container = ProviderContainer(
        overrides: [
          homeRepositoryProvider.overrideWithValue(FailingHomeRepository()),
        ],
      );
      addTearDown(container.dispose);

      AsyncValue<HomeFeedData>? capturedState;
      container.listen(homeControllerProvider, (_, next) {
        capturedState = next;
      });

      try {
        await container.read(homeControllerProvider.future);
      } catch (_) {}

      expect(capturedState, isA<AsyncError<HomeFeedData>>());
      expect(
        container.read(homeControllerProvider),
        isA<AsyncError<HomeFeedData>>(),
      );
    });

    test('refresh() updates feed data', () async {
      final repo = MockHomeRepository(latency: Duration.zero);
      final container = ProviderContainer(
        overrides: [
          homeRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);

      container.listen(homeControllerProvider, (_, _) {});

      await container.read(homeControllerProvider.future);
      expect(
        container.read(homeControllerProvider).value?.favoriteTrendingIndices.contains(0),
        isTrue,
      );

      // Mutate underlying repo
      await repo.toggleFavoriteTrending(0);

      // Refresh controller
      await container.read(homeControllerProvider.notifier).refresh();

      expect(
        container.read(homeControllerProvider).value?.favoriteTrendingIndices.contains(0),
        isFalse,
      );
    });

    test('toggleFavorite() optimistically updates state', () async {
      final repo = MockHomeRepository(latency: Duration.zero);
      final container = ProviderContainer(
        overrides: [
          homeRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);

      container.listen(homeControllerProvider, (_, _) {});

      await container.read(homeControllerProvider.future);
      final controller = container.read(homeControllerProvider.notifier);

      // Toggle index 1 (starts false)
      await controller.toggleFavorite(1);
      expect(
        container.read(homeControllerProvider).value?.favoriteTrendingIndices.contains(1),
        isTrue,
      );

      // Toggle index 1 again (should remove)
      await controller.toggleFavorite(1);
      expect(
        container.read(homeControllerProvider).value?.favoriteTrendingIndices.contains(1),
        isFalse,
      );
    });
  });
}
