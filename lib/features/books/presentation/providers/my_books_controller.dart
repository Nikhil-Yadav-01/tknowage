import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/my_books_repository_provider.dart';
import '../../domain/models/listed_book.dart';
import '../../domain/models/my_books_feed_data.dart';
import '../../domain/models/my_books_tab.dart';
import '../../domain/models/wishlist_book.dart';

/// Shared requested sub-tab for My Books so deep links (e.g. Home stats cards)
/// work cleanly even before the My Books branch mounts.
final myBooksSelectedTabProvider = StateProvider<MyBooksTab>(
  (ref) => MyBooksTab.active,
);

/// Riverpod controller managing state for the My Books screen and its 5 sub-tabs.
class MyBooksController extends AutoDisposeAsyncNotifier<MyBooksFeedData> {
  MyBooksTab _selectedTab = MyBooksTab.active;

  MyBooksTab get selectedTab => _selectedTab;

  @override
  FutureOr<MyBooksFeedData> build() async {
    _selectedTab = ref.read(myBooksSelectedTabProvider);
    ref.listen<MyBooksTab>(myBooksSelectedTabProvider, (_, next) {
      _applySelectedTab(next);
    });
    final repository = ref.watch(myBooksRepositoryProvider);
    final feed = await repository.getMyBooksFeed();
    return feed.copyWith(selectedTab: _selectedTab);
  }

  /// Changes the currently active sub-tab.
  void selectTab(MyBooksTab tab) {
    _applySelectedTab(tab);
    if (ref.read(myBooksSelectedTabProvider) != tab) {
      ref.read(myBooksSelectedTabProvider.notifier).state = tab;
    }
  }

  void _applySelectedTab(MyBooksTab tab) {
    if (_selectedTab == tab) return;
    _selectedTab = tab;
    if (state.hasValue) {
      state = AsyncData(state.value!.copyWith(selectedTab: tab));
    }
  }

  /// Removes a book from the user's wishlist optimistically and calls repository.
  Future<void> removeFromWishlist(WishlistBook book) async {
    final currentData = state.value;
    if (currentData == null) return;

    // Optimistic local update
    final updatedList = currentData.wishlistBooks
        .where((b) => b.title != book.title)
        .toList();
    state = AsyncData(currentData.copyWith(wishlistBooks: updatedList));

    try {
      final repository = ref.read(myBooksRepositoryProvider);
      await repository.removeFromWishlist(book);
    } catch (e, st) {
      // Revert if failed
      state = AsyncData(currentData);
      state = AsyncError(e, st);
    }
  }

  /// Removes a book listing optimistically and calls repository.
  Future<void> removeListing(ListedBook book) async {
    final currentData = state.value;
    if (currentData == null) return;

    // Optimistic local update
    final updatedList = currentData.listedBooks
        .where((b) => b.title != book.title)
        .toList();
    state = AsyncData(currentData.copyWith(listedBooks: updatedList));

    try {
      final repository = ref.read(myBooksRepositoryProvider);
      await repository.removeListing(book);
    } catch (e, st) {
      // Revert if failed
      state = AsyncData(currentData);
      state = AsyncError(e, st);
    }
  }

  /// Adds a new book listing optimistically to the listed books list.
  void addListing(ListedBook book) {
    final currentData = state.value;
    if (currentData != null) {
      final updatedList = [book, ...currentData.listedBooks];
      state = AsyncData(currentData.copyWith(listedBooks: updatedList));
    }
  }

  /// Pull-to-refresh handler that reloads the feed.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(myBooksRepositoryProvider);
      final feed = await repository.getMyBooksFeed();
      return feed.copyWith(selectedTab: _selectedTab);
    });
  }
}

/// Provider for [MyBooksController].
final myBooksControllerProvider =
    AutoDisposeAsyncNotifierProvider<MyBooksController, MyBooksFeedData>(
  MyBooksController.new,
);
