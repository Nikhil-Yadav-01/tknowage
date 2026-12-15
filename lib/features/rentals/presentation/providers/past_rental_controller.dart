import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../books/presentation/providers/cart_controller.dart';
import '../../data/repositories/rentals_repository_provider.dart';
import '../../domain/models/past_rental_details.dart';
import '../../domain/repositories/rentals_repository.dart';

export '../../domain/models/past_rental_details.dart';

/// Immutable query parameter for family provider lookup and navigation.
class PastRentalQuery {
  final String rentalId;
  final String bookTitle;
  final String imageUrl;
  final String returnedDate;
  final String totalPaid;
  final int? listingId;
  final int? bookId;

  const PastRentalQuery({
    this.rentalId = '',
    this.bookTitle = '',
    this.imageUrl = '',
    this.returnedDate = '',
    this.totalPaid = '',
    this.listingId,
    this.bookId,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PastRentalQuery &&
          runtimeType == other.runtimeType &&
          rentalId == other.rentalId &&
          bookTitle == other.bookTitle &&
          listingId == other.listingId &&
          bookId == other.bookId;

  @override
  int get hashCode => Object.hash(rentalId, bookTitle, listingId, bookId);
}

/// Family AsyncNotifier managing past rental detail state.
class PastRentalController
    extends AutoDisposeFamilyAsyncNotifier<PastRentalDetails, PastRentalQuery> {
  RentalsRepository get _repository => ref.read(rentalsRepositoryProvider);

  @override
  Future<PastRentalDetails> build(PastRentalQuery arg) async {
    return _repository.getPastRentalDetails(
      rentalId: arg.rentalId.isNotEmpty ? arg.rentalId : null,
      bookTitle: arg.bookTitle.isNotEmpty ? arg.bookTitle : null,
    );
  }

  /// Refreshes past rental details.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repository.getPastRentalDetails(
        rentalId: arg.rentalId.isNotEmpty ? arg.rentalId : null,
        bookTitle: arg.bookTitle.isNotEmpty ? arg.bookTitle : null,
      ),
    );
  }

  /// Triggers renting the book again.
  Future<void> rentAgain() async {
    final current = state.valueOrNull;
    final id = current?.rentalId ?? arg.rentalId;
    final title = current?.bookTitle ?? arg.bookTitle;
    final listingId = current?.listingId ?? arg.listingId;

    await _repository.rentAgain(
      rentalId: id,
      listingId: listingId,
      bookTitle: title,
    );
    ref.invalidate(cartControllerProvider);
  }

  /// Submits rating and review.
  Future<void> submitReview(int rating, String review) async {
    final current = state.valueOrNull;
    final id = current?.rentalId ?? arg.rentalId;
    final bookId = current?.bookId ?? arg.bookId;

    await _repository.submitRentalReview(
      rentalId: id,
      bookId: bookId,
      rating: rating,
      review: review,
    );
  }
}

/// Provider exposing [PastRentalController] family.
final pastRentalControllerProvider = AsyncNotifierProvider.autoDispose
    .family<PastRentalController, PastRentalDetails, PastRentalQuery>(
  PastRentalController.new,
);
