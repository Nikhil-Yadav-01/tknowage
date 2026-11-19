import '../models/cart_feed_data.dart';

abstract class CartRepository {
  /// Fetches the user's active shopping cart, optionally seeding an initial item.
  Future<CartFeedData> getCart({
    String? initialTitle,
    double? initialPrice,
    bool? isRental,
    String? author,
  });

  /// Updates quantity of an item in the cart. If quantity <= 0, the item is removed.
  Future<CartFeedData> updateQuantity(String itemId, int quantity);

  /// Updates rental duration in days for a rental cart item.
  Future<CartFeedData> updateRentalDays(String itemId, int rentalDays);

  /// Removes an item from the cart.
  Future<CartFeedData> removeItem(String itemId);

  /// Clears all items from the cart.
  Future<CartFeedData> clearCart();
}
