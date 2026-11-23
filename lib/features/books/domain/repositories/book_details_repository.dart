import '../models/book_details.dart';

abstract class BookDetailsRepository {
  /// Fetches detailed book information by title and author.
  Future<BookDetails> getBookDetails(
    String bookTitle, {
    int? listingId,
    String? author,
    double? defaultBuyPrice,
    double? defaultRentPrice,
  });

  /// Toggles favorite status for the book.
  Future<BookDetails> toggleFavorite(String bookId);

  /// Performs an add to cart action for either rental or purchase.
  Future<void> addToCart(String bookId, {required bool isRental});
}
