import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../auth/domain/policies/verification_policy.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../data/dto/book_dtos.dart';
import '../../data/repositories/my_books_repository_provider.dart';
import '../../domain/models/listed_book.dart';
import '../../domain/models/my_books_feed_data.dart';
import '../../domain/models/my_books_tab.dart';
import '../../domain/models/wishlist_book.dart';
import 'cart_controller.dart';

/// Shared requested sub-tab for My Books so deep links (e.g. Home stats cards)
/// work cleanly even before the My Books branch mounts.
final myBooksSelectedTabProvider = StateProvider<MyBooksTab>(
  (ref) => MyBooksTab.active,
);

/// Riverpod controller managing state for the My Books screen and its 5 sub-tabs.
class MyBooksController extends AutoDisposeAsyncNotifier<MyBooksFeedData> {
  MyBooksTab _selectedTab = MyBooksTab.active;
  final Set<String> _movingWishlistKeys = {};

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
  ///
  /// Returns `null` on success or a friendly error message on failure (reverting state).
  Future<String?> removeFromWishlist(WishlistBook book) async {
    final currentData = state.value;
    if (currentData == null) return null;

    // Optimistic local update
    final updatedList = currentData.wishlistBooks
        .where((b) =>
            (book.listingId != null && b.listingId != null)
                ? b.listingId != book.listingId
                : b.title != book.title)
        .toList();
    state = AsyncData(currentData.copyWith(wishlistBooks: updatedList));

    try {
      final repository = ref.read(myBooksRepositoryProvider);
      await repository.removeFromWishlist(book);
      return null;
    } catch (e) {
      state = AsyncData(currentData);
      return AppFailure.from(e).message;
    }
  }

  /// Moves a wishlist book to the user's shopping cart.
  ///
  /// Returns `null` on success or a friendly error message on failure.
  Future<String?> moveWishlistToCart(WishlistBook book) async {
    final key = '${book.listingId ?? book.bookId ?? book.title}';
    if (!_movingWishlistKeys.add(key)) return null;
    try {
      final repository = ref.read(myBooksRepositoryProvider);
      await repository.moveWishlistToCart(book);
      ref.invalidate(cartControllerProvider);
      return null;
    } catch (e) {
      return AppFailure.from(e).message;
    } finally {
      _movingWishlistKeys.remove(key);
    }
  }

  /// Removes a book listing optimistically and calls repository.
  ///
  /// Returns `null` on success or a friendly error message on failure (reverting state).
  Future<String?> removeListing(ListedBook book) async {
    final authUser = ref.read(authSessionProvider).user;
    if (!VerificationPolicy.canListBook(authUser)) {
      return VerificationPolicy.restrictionMessageFor(
        authUser,
        actionLabel: 'manage book listings',
      );
    }

    final currentData = state.value;
    if (currentData == null) return null;

    // Optimistic local update
    final updatedList = currentData.listedBooks
        .where((b) =>
            (book.listingId != null && b.listingId != null)
                ? b.listingId != book.listingId
                : b.title != book.title)
        .toList();
    state = AsyncData(currentData.copyWith(listedBooks: updatedList));

    try {
      final repository = ref.read(myBooksRepositoryProvider);
      await repository.removeListing(book);
      return null;
    } catch (e) {
      state = AsyncData(currentData);
      return AppFailure.from(e).message;
    }
  }

  /// Updates an existing listing via the repository and refreshes the feed.
  ///
  /// Returns `null` on success or a friendly error message on failure.
  Future<String?> updateListing(
    ListedBook book,
    UpdateListingRequestDto request,
  ) async {
    final authUser = ref.read(authSessionProvider).user;
    if (!VerificationPolicy.canListBook(authUser)) {
      return VerificationPolicy.restrictionMessageFor(
        authUser,
        actionLabel: 'manage book listings',
      );
    }

    try {
      final repository = ref.read(myBooksRepositoryProvider);
      await repository.updateListing(book, request);
      await refresh();
      return null;
    } catch (e) {
      return AppFailure.from(e).message;
    }
  }

  /// Publishes a new book listing via the repository and refreshes the feed.
  ///
  /// Returns `null` on success or a friendly error message on failure.
  Future<String?> createListing(AddBookRequestDto request) async {
    final authUser = ref.read(authSessionProvider).user;
    if (!VerificationPolicy.canListBook(authUser)) {
      return VerificationPolicy.restrictionMessageFor(
        authUser,
        actionLabel: 'list a book',
      );
    }

    try {
      final repository = ref.read(myBooksRepositoryProvider);
      await repository.addListing(request);
      await refresh();
      return null;
    } catch (e) {
      return AppFailure.from(e).message;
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
    state = const AsyncLoading<MyBooksFeedData>().copyWithPrevious(state);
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
