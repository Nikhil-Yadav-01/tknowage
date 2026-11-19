import '../models/return_book_order.dart';

/// Abstract contract for Returns feature operations.
abstract class ReturnsRepository {
  /// Fetches return order details for the given book or rental ID.
  Future<ReturnBookOrder> getReturnOrderDetails({
    String? rentalId,
    String? bookTitle,
  });

  /// Confirms returning the book with the chosen [ReturnMethod].
  Future<void> confirmReturn({
    required String rentalId,
    required ReturnMethod method,
  });
}
