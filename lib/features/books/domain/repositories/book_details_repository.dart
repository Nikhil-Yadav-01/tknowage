import '../models/book_details.dart';
import '../models/book_review.dart';

abstract class BookDetailsRepository {
  /// Fetches detailed book information by listing ID or fallback title/author.
  Future<BookDetails> getBookDetails(
    String bookTitle, {
    int? listingId,
    String? author,
    double? defaultBuyPrice,
    double? defaultRentPrice,
  });

  /// Toggles favorite/wishlist status for the active book.
  Future<BookDetails> toggleFavorite(
    String bookId, {
    BookDetails? currentBook,
  });

  /// Adds the book listing to cart for purchase or rental if not already present.
  ///
  /// Returns `true` when the item was added to cart, or `false` if an entry
  /// for the same listing and transaction mode already existed in cart.
  Future<bool> addToCart(
    String bookId, {
    required bool isRental,
    int? listingId,
    int quantity = 1,
    int rentDays = 7,
  });

  /// Submits a reader review and returns the updated reviews list.
  Future<List<BookReview>> submitReview({
    required int bookId,
    required int rating,
    required String comment,
  });
}
