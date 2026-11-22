import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/rentals_repository_provider.dart';
import '../../domain/models/rental_history_feed_data.dart';

export '../../domain/models/rental_history_feed_data.dart';
export '../../domain/models/rental_history_item.dart';

/// Notifier controller managing the rental history feed, filtering, and search.
class RentalHistoryController
    extends AutoDisposeAsyncNotifier<RentalHistoryFeedData> {
  @override
  FutureOr<RentalHistoryFeedData> build() async {
    final repository = ref.watch(rentalsRepositoryProvider);
    return repository.getRentalHistory();
  }

  /// Sets the active filter tab ('All', 'Active', 'Completed', 'Late').
  void setFilter(String filter) {
    final current = state.valueOrNull;
    if (current == null) return;

    state = AsyncData(current.copyWith(selectedFilter: filter));
  }

  /// Updates the search query to filter rentals by title or author.
  void setSearchQuery(String query) {
    final current = state.valueOrNull;
    if (current == null) return;

    state = AsyncData(current.copyWith(searchQuery: query.trim()));
  }

  /// Refreshes the rental history feed from the repository.
  Future<void> refresh() async {
    final currentFilter = state.valueOrNull?.selectedFilter ?? 'All';
    final currentQuery = state.valueOrNull?.searchQuery ?? '';

    state = const AsyncLoading<RentalHistoryFeedData>().copyWithPrevious(state);

    final nextState = await AsyncValue.guard(() async {
      final repository = ref.read(rentalsRepositoryProvider);
      final feed = await repository.getRentalHistory(
        filter: currentFilter,
        query: currentQuery,
      );
      return feed.copyWith(
        selectedFilter: currentFilter,
        searchQuery: currentQuery,
      );
    });

    state = nextState;
  }
}

/// Riverpod provider for [RentalHistoryController].
final rentalHistoryControllerProvider = AsyncNotifierProvider.autoDispose<
    RentalHistoryController, RentalHistoryFeedData>(
  RentalHistoryController.new,
);
