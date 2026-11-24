import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/explore_repository_provider.dart';
import '../../domain/models/explore_filter.dart';
import '../../domain/models/search_book_item.dart';
import '../../domain/models/search_filter_chip_data.dart';
import '../../domain/models/search_results_feed_data.dart';

export '../../domain/models/search_filter_chip_data.dart';
export '../../domain/models/search_results_feed_data.dart';

/// Parameter class representing the initial configuration for the SearchResults screen.
class SearchResultsQuery {
  final String query;
  final List<SearchBookItem> initialBooks;
  final List<SearchFilterChipData> initialFilters;

  const SearchResultsQuery({
    this.query = '',
    this.initialBooks = const [],
    this.initialFilters = const [],
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SearchResultsQuery &&
          runtimeType == other.runtimeType &&
          query == other.query;

  @override
  int get hashCode => query.hashCode;
}

/// Family notifier managing search query, filtering, and book list state.
class SearchResultsController
    extends AutoDisposeFamilyAsyncNotifier<SearchResultsFeedData, SearchResultsQuery> {
  @override
  FutureOr<SearchResultsFeedData> build(SearchResultsQuery arg) async {
    final repo = ref.watch(exploreRepositoryProvider);

    // If initialBooks were explicitly supplied with no initial query, use them.
    if (arg.initialBooks.isNotEmpty && arg.query.trim().isEmpty) {
      return SearchResultsFeedData(
        query: arg.query,
        books: arg.initialBooks,
        activeFilters: arg.initialFilters,
      );
    }

    final books = await repo.getSearchBooks(query: arg.query);
    return SearchResultsFeedData(
      query: arg.query,
      books: books,
      activeFilters: arg.initialFilters,
    );
  }

  /// Submits a new search query and updates results.
  Future<void> search(String query) async {
    final trimmed = query.trim();
    final currentFilters = state.value?.activeFilters ?? const [];

    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final repo = ref.read(exploreRepositoryProvider);
      final books = await repo.getSearchBooks(query: trimmed);
      return SearchResultsFeedData(
        query: trimmed,
        books: books,
        activeFilters: currentFilters,
      );
    });
  }

  /// Clears the active search query.
  Future<void> clearSearch() async {
    await search('');
  }

  /// Applies an [ExploreFilter] and updates active filter chips and book list.
  Future<void> applyFilter(
    ExploreFilter filter,
    List<SearchFilterChipData> activeFilters,
  ) async {
    final currentQuery = state.valueOrNull?.query ?? arg.query;

    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final repo = ref.read(exploreRepositoryProvider);
      final books = await repo.getSearchBooks(
        query: currentQuery,
        filter: filter,
      );
      return SearchResultsFeedData(
        query: currentQuery,
        books: books,
        activeFilters: activeFilters,
      );
    });
  }

  /// Removes an active filter chip.
  void removeFilter(SearchFilterChipData filter) {
    final current = state.valueOrNull;
    if (current == null) return;

    final updatedFilters =
        current.activeFilters.where((f) => f.id != filter.id).toList();

    state = AsyncData(current.copyWith(activeFilters: updatedFilters));
  }

  /// Optimistically toggles favorite status for a search book item.
  Future<void> toggleFavorite(String bookId) async {
    final current = state.valueOrNull;
    if (current == null) return;

    final index = current.books.indexWhere((b) => b.id == bookId);
    if (index == -1) return;

    final originalBook = current.books[index];
    final updatedBook = originalBook.copyWith(
      isFavorite: !originalBook.isFavorite,
    );

    final updatedList = List<SearchBookItem>.from(current.books);
    updatedList[index] = updatedBook;

    // Optimistic update
    state = AsyncData(current.copyWith(books: updatedList));

    try {
      final repo = ref.read(exploreRepositoryProvider);
      await repo.toggleSearchFavorite(bookId);
    } catch (e, st) {
      // Rollback on error
      final rollbackList = List<SearchBookItem>.from(current.books);
      rollbackList[index] = originalBook;
      state = AsyncData(current.copyWith(books: rollbackList));
      state = AsyncError(e, st);
    }
  }

  /// Refreshes the search feed with the current active query.
  Future<void> refresh() async {
    final currentQuery = state.valueOrNull?.query ?? arg.query;
    final currentFilters = state.valueOrNull?.activeFilters ?? arg.initialFilters;

    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final repo = ref.read(exploreRepositoryProvider);
      final books = await repo.getSearchBooks(query: currentQuery);
      return SearchResultsFeedData(
        query: currentQuery,
        books: books,
        activeFilters: currentFilters,
      );
    });
  }
}

/// Riverpod family provider for [SearchResultsController].
final searchResultsControllerProvider = AsyncNotifierProvider.autoDispose
    .family<SearchResultsController, SearchResultsFeedData, SearchResultsQuery>(
  SearchResultsController.new,
);
