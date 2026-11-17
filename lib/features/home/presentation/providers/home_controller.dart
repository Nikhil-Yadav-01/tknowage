import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/home_repository_provider.dart';
import '../../domain/models/home_feed_data.dart';

/// Riverpod controller managing the Home feed presentation state.
class HomeController extends AutoDisposeAsyncNotifier<HomeFeedData> {
  @override
  FutureOr<HomeFeedData> build() {
    return ref.watch(homeRepositoryProvider).getHomeFeed();
  }

  /// Refreshes the feed (used for pull-to-refresh or retry).
  ///
  /// Preserves previous data during load to prevent jarring UI flicker.
  Future<void> refresh() async {
    state = const AsyncLoading<HomeFeedData>().copyWithPrevious(state);
    state = await AsyncValue.guard(
      () => ref.read(homeRepositoryProvider).getHomeFeed(),
    );
  }

  /// Toggles favorite status for a trending book by index with optimistic UI update.
  Future<void> toggleFavorite(int index) async {
    final current = state.value;
    if (current == null) return;

    final updatedFavorites = Set<int>.from(current.favoriteTrendingIndices);
    if (updatedFavorites.contains(index)) {
      updatedFavorites.remove(index);
    } else {
      updatedFavorites.add(index);
    }

    // Optimistic UI state
    state = AsyncData(
      current.copyWith(favoriteTrendingIndices: updatedFavorites),
    );

    try {
      await ref.read(homeRepositoryProvider).toggleFavoriteTrending(index);
    } catch (error, stackTrace) {
      // Revert to previous on failure
      state = AsyncData(current);
      state =
          AsyncError<HomeFeedData>(error, stackTrace).copyWithPrevious(state);
    }
  }
}

/// Provider exposing [HomeController] to the UI.
final homeControllerProvider =
    AsyncNotifierProvider.autoDispose<HomeController, HomeFeedData>(() {
  return HomeController();
});
