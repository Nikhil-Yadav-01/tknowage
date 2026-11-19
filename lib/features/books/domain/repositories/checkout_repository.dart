import '../models/checkout_order.dart';

abstract class CheckoutRepository {
  /// Places an order with user details, shipping address, and payment total.
  Future<CheckoutOrder> placeOrder({
    required String bookTitle,
    required double total,
    required bool isRental,
    required String fullName,
    required String mobile,
    required String deliveryAddress,
  });

  /// Retrieves the most recently placed order, if any.
  Future<CheckoutOrder?> getLastOrder();
}
