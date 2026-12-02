import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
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
  ExploreFilter? _activeFilter;
  bool _isDisposed = false;

  @override
  FutureOr<SearchResultsFeedData> build(SearchResultsQuery arg) async {
    _isDisposed = false;
    ref.onDispose(() => _isDisposed = true);
    _activeFilter = _filterFromChips(arg.initialFilters);

    final repo = ref.watch(exploreRepositoryProvider);

    // If initialBooks were explicitly supplied with no initial query, use them.
    if (arg.initialBooks.isNotEmpty && arg.query.trim().isEmpty) {
      return SearchResultsFeedData(
        query: arg.query,
        books: arg.initialBooks,
        activeFilters: arg.initialFilters,
      );
    }

    final books = await repo.getSearchBooks(
      query: arg.query,
      filter: _activeFilter,
    );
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
      final books = await repo.getSearchBooks(
        query: trimmed,
        filter: _activeFilter,
      );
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
    _activeFilter = filter;
    final currentQuery = state.valueOrNull?.query ?? arg.query;

    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final repo = ref.read(exploreRepositoryProvider);
      final books = await repo.getSearchBooks(
        query: currentQuery,
        filter: _activeFilter,
      );
      return SearchResultsFeedData(
        query: currentQuery,
        books: books,
        activeFilters: activeFilters,
      );
    });
  }

  /// Removes an active filter chip and updates results when filter criteria change.
  void removeFilter(SearchFilterChipData filter) {
    final current = state.valueOrNull;
    if (current == null) return;

    final updatedFilters =
        current.activeFilters.where((f) => f.id != filter.id).toList();
    final updatedFilterModel = _removeChipFromFilter(_activeFilter, filter.id) ??
        _filterFromChips(updatedFilters);
    final bool shouldReload = updatedFilterModel != _activeFilter;
    _activeFilter = updatedFilterModel;

    state = AsyncData(current.copyWith(activeFilters: updatedFilters));

    if (shouldReload) {
      unawaited(_reloadAfterFilterRemoval(current.query, updatedFilters));
    }
  }

  Future<void> _reloadAfterFilterRemoval(
    String query,
    List<SearchFilterChipData> activeFilters,
  ) async {
    try {
      final repo = ref.read(exploreRepositoryProvider);
      final books = await repo.getSearchBooks(
        query: query,
        filter: _activeFilter,
      );
      if (_isDisposed) return;
      final latest = state.valueOrNull;
      state = AsyncData(
        SearchResultsFeedData(
          query: latest?.query ?? query,
          books: books,
          activeFilters: latest?.activeFilters ?? activeFilters,
        ),
      );
    } catch (_) {
      // Keep current results visible if background filter reload fails.
    }
  }

  /// Optimistically toggles favorite status for a search book item.
  ///
  /// Returns a friendly error message if the remote mutation fails and reverts
  /// the optimistic state without replacing the visible search results.
  Future<String?> toggleFavorite(String bookId) async {
    final current = state.valueOrNull;
    if (current == null) return null;

    final index = current.books.indexWhere((b) => b.id == bookId);
    if (index == -1) return null;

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
      final synced = await repo.toggleSearchFavorite(bookId);
      if (_isDisposed) return null;
      final latest = state.valueOrNull;
      if (latest != null) {
        final latestIdx = latest.books.indexWhere((b) => b.id == bookId);
        if (latestIdx != -1) {
          final merged = List<SearchBookItem>.from(latest.books);
          merged[latestIdx] = merged[latestIdx].copyWith(
            isFavorite: synced.isFavorite,
          );
          state = AsyncData(latest.copyWith(books: merged));
        }
      }
      return null;
    } catch (e) {
      if (!_isDisposed) {
        final rollbackList = List<SearchBookItem>.from(current.books);
        rollbackList[index] = originalBook;
        state = AsyncData(current.copyWith(books: rollbackList));
      }
      return AppFailure.from(e).message;
    }
  }

  /// Refreshes the search feed with the current active query.
  Future<void> refresh() async {
    final currentQuery = state.valueOrNull?.query ?? arg.query;
    final currentFilters = state.valueOrNull?.activeFilters ?? arg.initialFilters;

    state = const AsyncLoading<SearchResultsFeedData>().copyWithPrevious(state);

    state = await AsyncValue.guard(() async {
      final repo = ref.read(exploreRepositoryProvider);
      final books = await repo.getSearchBooks(
        query: currentQuery,
        filter: _activeFilter,
      );
      return SearchResultsFeedData(
        query: currentQuery,
        books: books,
        activeFilters: currentFilters,
      );
    });
  }

  ExploreFilter? _filterFromChips(List<SearchFilterChipData> chips) {
    if (chips.isEmpty) return null;

    var service = ExploreServiceType.both;
    double minPrice = 0;
    double maxPrice = 2000;
    double maxDistance = 20;
    bool availableNow = false;
    bool cafePickup = false;
    bool homeDelivery = false;
    var condition = ExploreBookCondition.all;
    bool hasKnownConstraint = false;

    for (final chip in chips) {
      switch (chip.id) {
        case 'service':
          hasKnownConstraint = true;
          final lower = chip.label.toLowerCase();
          if (lower.contains('both') || lower.contains('rent & buy')) {
            service = ExploreServiceType.both;
          } else if (lower.contains('buy')) {
            service = ExploreServiceType.buy;
          } else if (lower.contains('rent')) {
            service = ExploreServiceType.rent;
          }
          break;
        case 'price':
          final matches = RegExp(r'(\d+)').allMatches(chip.label).toList();
          if (matches.length >= 2) {
            minPrice = double.tryParse(matches[0].group(1)!) ?? 0;
            maxPrice = double.tryParse(matches[1].group(1)!) ?? 2000;
            hasKnownConstraint = true;
          } else if (matches.length == 1) {
            maxPrice = double.tryParse(matches[0].group(1)!) ?? 2000;
            hasKnownConstraint = true;
          }
          break;
        case 'distance':
          final match = RegExp(r'(\d+)').firstMatch(chip.label);
          if (match != null) {
            maxDistance = double.tryParse(match.group(1)!) ?? 20;
            hasKnownConstraint = true;
          }
          break;
        case 'available':
          availableNow = true;
          hasKnownConstraint = true;
          break;
        case 'pickup':
          cafePickup = true;
          hasKnownConstraint = true;
          break;
        case 'delivery':
          homeDelivery = true;
          hasKnownConstraint = true;
          break;
        case 'condition':
          final lower = chip.label.toLowerCase();
          if (lower == 'new') {
            condition = ExploreBookCondition.newBook;
            hasKnownConstraint = true;
          } else if (lower == 'like new') {
            condition = ExploreBookCondition.likeNew;
            hasKnownConstraint = true;
          } else if (lower == 'good') {
            condition = ExploreBookCondition.good;
            hasKnownConstraint = true;
          } else if (lower == 'old') {
            condition = ExploreBookCondition.old;
            hasKnownConstraint = true;
          } else if (lower == 'used') {
            condition = ExploreBookCondition.used;
            hasKnownConstraint = true;
          }
          break;
      }
    }

    if (!hasKnownConstraint) return null;
    return ExploreFilter(
      serviceType: service,
      minPrice: minPrice,
      maxPrice: maxPrice,
      maxDistance: maxDistance,
      condition: condition,
      availableNow: availableNow,
      cafePickup: cafePickup,
      homeDelivery: homeDelivery,
    );
  }

  ExploreFilter? _removeChipFromFilter(ExploreFilter? current, String chipId) {
    if (current == null) return null;
    switch (chipId) {
      case 'service':
        return current.copyWith(serviceType: ExploreServiceType.both);
      case 'price':
        return current.copyWith(minPrice: 0, maxPrice: 2000);
      case 'distance':
        return current.copyWith(maxDistance: 20);
      case 'available':
        return current.copyWith(availableNow: false);
      case 'pickup':
        return current.copyWith(cafePickup: false);
      case 'delivery':
        return current.copyWith(homeDelivery: false);
      case 'condition':
        return current.copyWith(condition: ExploreBookCondition.all);
      default:
        return current;
    }
  }
}

/// Riverpod family provider for [SearchResultsController].
final searchResultsControllerProvider = AsyncNotifierProvider.autoDispose
    .family<SearchResultsController, SearchResultsFeedData, SearchResultsQuery>(
  SearchResultsController.new,
);
