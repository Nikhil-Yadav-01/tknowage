import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../data/repositories/book_details_repository_provider.dart';
import '../../domain/models/book_details.dart';
import 'cart_controller.dart';

/// Immutable query parameter for loading a specific book's details.
class BookDetailsQuery {
  final int listingId;
  final String bookTitle;
  final String author;
  final double? buyPrice;
  final double? rentPrice;
  final String? coverImageUrl;
  final int? listingTypeId;
  final String? condition;
  final double? securityMoney;
  final String? categoryName;

  const BookDetailsQuery({
    required this.listingId,
    required this.bookTitle,
    required this.author,
    this.buyPrice,
    this.rentPrice,
    this.coverImageUrl,
    this.listingTypeId,
    this.condition,
    this.securityMoney,
    this.categoryName,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookDetailsQuery &&
          runtimeType == other.runtimeType &&
          listingId == other.listingId &&
          bookTitle == other.bookTitle &&
          author == other.author &&
          buyPrice == other.buyPrice &&
          rentPrice == other.rentPrice &&
          coverImageUrl == other.coverImageUrl &&
          listingTypeId == other.listingTypeId &&
          condition == other.condition &&
          securityMoney == other.securityMoney &&
          categoryName == other.categoryName;

  @override
  int get hashCode => Object.hash(
        listingId,
        bookTitle,
        author,
        buyPrice,
        rentPrice,
        coverImageUrl,
        listingTypeId,
        condition,
        securityMoney,
        categoryName,
      );
}

/// Provider for [BookDetailsController] family keyed by [BookDetailsQuery].
final bookDetailsControllerProvider = AutoDisposeAsyncNotifierProviderFamily<
    BookDetailsController, BookDetails, BookDetailsQuery>(
  BookDetailsController.new,
);

/// State controller managing book details, reader reviews, wishlist, and cart actions.
class BookDetailsController
    extends AutoDisposeFamilyAsyncNotifier<BookDetails, BookDetailsQuery> {
  Future<BookDetails> _loadDetails(BookDetailsQuery query) async {
    final repository = ref.read(bookDetailsRepositoryProvider);
    final book = await repository.getBookDetails(
      query.bookTitle,
      listingId: query.listingId,
      author: query.author,
      defaultBuyPrice: query.buyPrice,
      defaultRentPrice: query.rentPrice,
    );

    if (book.id.isEmpty && book.title.isEmpty) {
      return book;
    }

    final fallbackCover = ApiEndpoints.resolveMediaUrl(query.coverImageUrl);
    final resolvedCover =
        (book.coverImageUrl != null && book.coverImageUrl!.trim().isNotEmpty)
            ? book.coverImageUrl
            : (fallbackCover.isNotEmpty ? fallbackCover : null);

    return book.copyWith(
      listingId: book.listingId > 0 ? book.listingId : query.listingId,
      listingTypeId:
          book.listingTypeId > 0 ? book.listingTypeId : query.listingTypeId,
      condition:
          book.condition.isNotEmpty ? book.condition : (query.condition ?? ''),
      securityMoney:
          book.securityMoney > 0 ? book.securityMoney : query.securityMoney,
      coverImageUrl: resolvedCover,
      category:
          book.category.isNotEmpty ? book.category : (query.categoryName ?? ''),
    );
  }

  @override
  FutureOr<BookDetails> build(BookDetailsQuery arg) {
    ref.watch(bookDetailsRepositoryProvider);
    return _loadDetails(arg);
  }

  /// Refreshes book details while keeping previous content visible during reload.
  Future<void> refresh() async {
    state = const AsyncLoading<BookDetails>().copyWithPrevious(state);
    state = await AsyncValue.guard(() => _loadDetails(arg));
  }

  /// Toggles wishlist/favorite status optimistically and reverts on failure.
  ///
  /// Returns `null` on success or a user-friendly error message on failure.
  Future<String?> toggleFavorite() async {
    final current = state.valueOrNull;
    if (current == null) return null;

    final optimistic = current.copyWith(isFavorite: !current.isFavorite);
    state = AsyncData(optimistic);

    try {
      final updated = await ref
          .read(bookDetailsRepositoryProvider)
          .toggleFavorite(current.id, currentBook: current);
      state = AsyncData(updated);
      return null;
    } catch (error) {
      state = AsyncData(current);
      return AppFailure.from(error).message;
    }
  }

  /// Submits a reader review and updates the book's reviews & average rating.
  ///
  /// Returns `null` on success or a user-friendly error message on failure.
  Future<String?> submitReview({
    required int rating,
    required String comment,
  }) async {
    final current = state.valueOrNull;
    if (current == null) return 'Book details are still loading.';

    final targetBookId = current.bookId ?? current.listingId;
    try {
      final updatedReviews = await ref
          .read(bookDetailsRepositoryProvider)
          .submitReview(
            bookId: targetBookId,
            rating: rating,
            comment: comment,
          );
      final double avgRating = updatedReviews.isEmpty
          ? current.rating
          : updatedReviews.map((r) => r.rating).reduce((a, b) => a + b) /
              updatedReviews.length;
      state = AsyncData(
        current.copyWith(
          reviews: updatedReviews,
          reviewsCount: updatedReviews.length,
          rating: avgRating,
        ),
      );
      return null;
    } catch (error) {
      return AppFailure.from(error).message;
    }
  }

  /// Adds the item to cart only if not already present for this mode.
  ///
  /// Returns `true` when added, or `false` when already in cart.
  Future<bool> addToCart({
    required bool isRental,
    int quantity = 1,
    int rentDays = 7,
  }) async {
    final current = state.valueOrNull;
    if (current == null) return false;

    try {
      final added = await ref.read(bookDetailsRepositoryProvider).addToCart(
            current.id,
            listingId: current.listingId,
            isRental: isRental,
            quantity: quantity,
            rentDays: rentDays,
          );
      ref.invalidate(cartControllerProvider);
      return added;
    } on ValidationFailure {
      await refresh();
      rethrow;
    }
  }
}
