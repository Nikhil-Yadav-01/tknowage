import '../models/active_rental_details.dart';
import '../models/rental_history_feed_data.dart';
import '../models/rental_history_item.dart';

/// Abstract contract for the Rentals feature repository.
abstract class RentalsRepository {
  /// Fetches the aggregated rental history feed.
  Future<RentalHistoryFeedData> getRentalHistory({
    String? filter,
    String? query,
  });

  /// Fetches the list of rentals.
  Future<List<RentalHistoryItem>> getRentals();

  /// Fetches the full details of an active rental order.
  Future<ActiveRentalDetails> getActiveRentalDetails({String? rentalId});
}
