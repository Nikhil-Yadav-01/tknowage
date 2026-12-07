import '../models/active_rental_details.dart';
import '../models/past_rental_details.dart';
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

  /// Fetches the full details of a completed past rental order.
  Future<PastRentalDetails> getPastRentalDetails({
    String? rentalId,
    String? bookTitle,
  });

  /// Submits a rating and review for a past rental.
  Future<void> submitRentalReview({
    required String rentalId,
    int? bookId,
    required int rating,
    required String review,
  });

  /// Re-rents a previously rented book.
  Future<void> rentAgain({
    required String rentalId,
    int? listingId,
    required String bookTitle,
  });
}
