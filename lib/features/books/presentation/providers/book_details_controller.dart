import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/book_details_repository_provider.dart';
import '../../domain/models/book_details.dart';

/// Immutable query parameter for loading a specific book's details.
class BookDetailsQuery {
  final String bookTitle;
  final String author;
  final double buyPrice;
  final double rentPrice;

  const BookDetailsQuery({
    this.bookTitle = 'Atomic Habits',
    this.author = 'James Clear',
    this.buyPrice = 349,
    this.rentPrice = 15,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookDetailsQuery &&
          runtimeType == other.runtimeType &&
          bookTitle == other.bookTitle &&
          author == other.author &&
          buyPrice == other.buyPrice &&
          rentPrice == other.rentPrice;

  @override
  int get hashCode => Object.hash(bookTitle, author, buyPrice, rentPrice);
}

/// Provider for [BookDetailsController] family keyed by [BookDetailsQuery].
final bookDetailsControllerProvider = AutoDisposeAsyncNotifierProviderFamily<
    BookDetailsController, BookDetails, BookDetailsQuery>(
  BookDetailsController.new,
);

/// State controller managing book details, reader reviews, nearby availability, and cart interactions.
class BookDetailsController
    extends AutoDisposeFamilyAsyncNotifier<BookDetails, BookDetailsQuery> {
  @override
  FutureOr<BookDetails> build(BookDetailsQuery arg) async {
    final repository = ref.watch(bookDetailsRepositoryProvider);
    return repository.getBookDetails(
      arg.bookTitle,
      author: arg.author,
      defaultBuyPrice: arg.buyPrice,
      defaultRentPrice: arg.rentPrice,
    );
  }

  /// Refreshes book details from the repository.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(bookDetailsRepositoryProvider);
      return repository.getBookDetails(
        arg.bookTitle,
        author: arg.author,
        defaultBuyPrice: arg.buyPrice,
        defaultRentPrice: arg.rentPrice,
      );
    });
  }

  /// Toggles favorite status for the current book with optimistic rollback on error.
  Future<void> toggleFavorite() async {
    final current = state.value;
    if (current == null) return;

    final optimistic = current.copyWith(isFavorite: !current.isFavorite);
    state = AsyncData(optimistic);

    try {
      final updated = await ref
          .read(bookDetailsRepositoryProvider)
          .toggleFavorite(current.id);
      state = AsyncData(updated);
    } catch (error, stackTrace) {
      state = AsyncData(current);
      state = AsyncError(error, stackTrace);
    }
  }

  /// Performs add to cart operation for either rental or purchase.
  Future<void> addToCart({required bool isRental}) async {
    final current = state.value;
    if (current == null) return;

    await ref
        .read(bookDetailsRepositoryProvider)
        .addToCart(current.id, isRental: isRental);
  }
}
