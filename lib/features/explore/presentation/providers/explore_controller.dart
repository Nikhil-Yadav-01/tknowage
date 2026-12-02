import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/explore_repository_provider.dart';
import '../../domain/models/explore_feed_data.dart';
import '../../domain/models/explore_filter.dart';

/// Controller managing state and user actions for the Explore screen.
class ExploreController extends AutoDisposeAsyncNotifier<ExploreFeedData> {
  String _selectedCategory = 'All';
  ExploreFilter? _activeFilter;

  String get selectedCategory => _selectedCategory;
  ExploreFilter? get activeFilter => _activeFilter;

  @override
  FutureOr<ExploreFeedData> build() async {
    final repository = ref.watch(exploreRepositoryProvider);
    return repository.getExploreFeed(
      category: _selectedCategory,
      filter: _activeFilter,
    );
  }

  /// Selects a category and re-fetches feed data matching the selection.
  Future<void> selectCategory(String category) async {
    if (_selectedCategory == category && state.hasValue) return;
    _selectedCategory = category;

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(exploreRepositoryProvider);
      return repository.getExploreFeed(
        category: _selectedCategory,
        filter: _activeFilter,
      );
    });
  }

  /// Applies active filters and refreshes the feed accordingly.
  Future<void> applyFilter(ExploreFilter filter) async {
    _activeFilter = filter;

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(exploreRepositoryProvider);
      return repository.getExploreFeed(
        category: _selectedCategory,
        filter: _activeFilter,
      );
    });
  }

  /// Resets active category and filter criteria and reloads the feed.
  Future<void> clearFilter() async {
    _selectedCategory = 'All';
    _activeFilter = null;

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(exploreRepositoryProvider);
      return repository.getExploreFeed(
        category: _selectedCategory,
        filter: null,
      );
    });
  }

  /// Pull-to-refresh handler that reloads the Explore feed.
  Future<void> refresh() async {
    state = const AsyncLoading<ExploreFeedData>().copyWithPrevious(state);
    state = await AsyncValue.guard(() async {
      final repository = ref.read(exploreRepositoryProvider);
      return repository.getExploreFeed(
        category: _selectedCategory,
        filter: _activeFilter,
      );
    });
  }
}

/// Provider for [ExploreController].
final exploreControllerProvider =
    AutoDisposeAsyncNotifierProvider<ExploreController, ExploreFeedData>(
  ExploreController.new,
);
