import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../data/repositories/returns_repository_provider.dart';
import '../../domain/models/return_book_order.dart';
import '../../domain/repositories/returns_repository.dart';

export '../../domain/models/return_book_order.dart';

/// Immutable query parameter for family provider lookup and navigation.
class ReturnBookQuery {
  final String rentalId;
  final String bookTitle;
  final String author;
  final String dueText;
  final String? bookImageUrl;

  const ReturnBookQuery({
    this.rentalId = '',
    this.bookTitle = '',
    this.author = '',
    this.dueText = '',
    this.bookImageUrl,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReturnBookQuery &&
          runtimeType == other.runtimeType &&
          rentalId == other.rentalId &&
          bookTitle == other.bookTitle;

  @override
  int get hashCode => Object.hash(rentalId, bookTitle);
}

/// Family AsyncNotifier managing return book order state.
class ReturnBookController
    extends AutoDisposeFamilyAsyncNotifier<ReturnBookOrder, ReturnBookQuery> {
  ReturnsRepository get _repository => ref.read(returnsRepositoryProvider);

  @override
  Future<ReturnBookOrder> build(ReturnBookQuery arg) async {
    final order = await _repository.getReturnOrderDetails(
      rentalId: arg.rentalId.isNotEmpty ? arg.rentalId : null,
      bookTitle: arg.bookTitle.isNotEmpty ? arg.bookTitle : null,
    );
    return _sanitizeSelection(order);
  }

  /// Refreshes return order details.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final order = await _repository.getReturnOrderDetails(
        rentalId: arg.rentalId.isNotEmpty ? arg.rentalId : null,
        bookTitle: arg.bookTitle.isNotEmpty ? arg.bookTitle : null,
      );
      return _sanitizeSelection(order);
    });
  }

  ReturnBookOrder _sanitizeSelection(ReturnBookOrder order) {
    if (order.selectedMethod == ReturnMethod.homePickup &&
        !order.isHomePickupAllowed) {
      return order.copyWith(selectedMethod: ReturnMethod.cafeDrop);
    }
    return order;
  }

  /// Updates the user's selected return method (Café drop or Home pickup).
  ///
  /// Returns `false` when [ReturnMethod.homePickup] is blocked because the user
  /// lacks an active paid membership.
  bool selectMethod(ReturnMethod method) {
    final current = state.valueOrNull;
    if (current == null) return false;
    if (method == ReturnMethod.homePickup && !current.isHomePickupAllowed) {
      return false;
    }
    state = AsyncData(current.copyWith(selectedMethod: method));
    return true;
  }

  /// Confirms returning the book with the currently selected method.
  Future<void> confirmReturn() async {
    final current = state.valueOrNull;
    final id = current?.rentalId ?? arg.rentalId;
    final method = current?.selectedMethod ?? ReturnMethod.cafeDrop;

    if (method == ReturnMethod.homePickup &&
        !(current?.isHomePickupAllowed ?? false)) {
      throw const ValidationFailure(
        'Home Pickup is available only with an active paid membership.',
      );
    }

    await _repository.confirmReturn(
      rentalId: id,
      method: method,
    );
  }
}

/// Provider exposing [ReturnBookController] family.
final returnBookControllerProvider = AsyncNotifierProvider.autoDispose
    .family<ReturnBookController, ReturnBookOrder, ReturnBookQuery>(
  ReturnBookController.new,
);
