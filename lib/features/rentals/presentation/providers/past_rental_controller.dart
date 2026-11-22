import 'package:flutter_riverpod/flutter_riverpod.dart';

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

  const PastRentalQuery({
    this.rentalId = '',
    this.bookTitle = '',
    this.imageUrl = '',
    this.returnedDate = '',
    this.totalPaid = '',
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PastRentalQuery &&
          runtimeType == other.runtimeType &&
          rentalId == other.rentalId &&
          bookTitle == other.bookTitle;

  @override
  int get hashCode => Object.hash(rentalId, bookTitle);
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

    await _repository.rentAgain(
      rentalId: id,
      bookTitle: title,
    );
  }

  /// Submits rating and review.
  Future<void> submitReview(int rating, String review) async {
    final current = state.valueOrNull;
    final id = current?.rentalId ?? arg.rentalId;

    await _repository.submitRentalReview(
      rentalId: id,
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
