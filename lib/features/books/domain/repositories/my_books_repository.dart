import '../../data/dto/book_dtos.dart';
import '../models/active_book.dart';
import '../models/history_book.dart';
import '../models/listed_book.dart';
import '../models/my_books_feed_data.dart';
import '../models/purchased_book.dart';
import '../models/wishlist_book.dart';

/// Abstract contract for My Books data management.
abstract class MyBooksRepository {
  /// Fetches the aggregated feed for all tabs.
  Future<MyBooksFeedData> getMyBooksFeed();

  /// Fetches active rented books.
  Future<List<ActiveBook>> getActiveBooks();

  /// Fetches user's listed books.
  Future<List<ListedBook>> getListedBooks();

  /// Fetches purchased books.
  Future<List<PurchasedBook>> getPurchasedBooks();

  /// Fetches past rental and purchase transactions.
  Future<List<HistoryBook>> getHistoryBooks();

  /// Fetches saved wishlist books.
  Future<List<WishlistBook>> getWishlistBooks();

  /// Removes an item from the user's wishlist.
  Future<void> removeFromWishlist(WishlistBook book);

  /// Moves a wishlist item to the user's shopping cart.
  Future<void> moveWishlistToCart(WishlistBook book);

  /// Removes a book listing from peer rental.
  Future<void> removeListing(ListedBook book);

  /// Adds a book listing for peer rental/sale.
  Future<void> addListing(AddBookRequestDto request);

  /// Fetches available book listing category names.
  Future<List<String>> getBookCategories();
}
