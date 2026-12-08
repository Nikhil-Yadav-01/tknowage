import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/app_failure.dart';
import '../../data/repositories/cart_repository_provider.dart';
import '../../domain/models/cart_feed_data.dart';

/// Immutable query used to initialize or seed the cart screen.
class CartInitialQuery {
  final String bookTitle;
  final String author;
  final double price;
  final bool isRental;

  const CartInitialQuery({
    this.bookTitle = '',
    this.author = '',
    this.price = 0.0,
    this.isRental = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CartInitialQuery &&
          runtimeType == other.runtimeType &&
          bookTitle == other.bookTitle &&
          author == other.author &&
          price == other.price &&
          isRental == other.isRental;

  @override
  int get hashCode => Object.hash(bookTitle, author, price, isRental);
}

/// Provider family for [CartController] keyed by [CartInitialQuery].
final cartControllerProvider = AutoDisposeAsyncNotifierProviderFamily<
    CartController, CartFeedData, CartInitialQuery>(
  CartController.new,
);

/// State controller managing active shopping cart, quantities, durations, and item removals.
class CartController
    extends AutoDisposeFamilyAsyncNotifier<CartFeedData, CartInitialQuery> {
  /// Last user-facing error message from a cart mutation (`null` on success).
  String? lastErrorMessage;

  @override
  FutureOr<CartFeedData> build(CartInitialQuery arg) async {
    final repository = ref.watch(cartRepositoryProvider);
    return repository.getCart(
      initialTitle: arg.bookTitle,
      initialPrice: arg.price > 0 ? arg.price : null,
      isRental: arg.isRental,
      author: arg.author,
    );
  }

  /// Refreshes cart data from the repository.
  Future<void> refresh() async {
    lastErrorMessage = null;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(cartRepositoryProvider);
      return repository.getCart(
        initialTitle: arg.bookTitle,
        initialPrice: arg.price > 0 ? arg.price : null,
        isRental: arg.isRental,
        author: arg.author,
      );
    });
  }

  /// Updates quantity of an item in the cart.
  Future<bool> updateQuantity(String itemId, int quantity) async {
    final current = state.valueOrNull;
    if (current == null) return false;
    lastErrorMessage = null;

    // Optimistic state calculation
    final updatedItems = current.items
        .map((item) {
          if (item.id == itemId) {
            return item.copyWith(quantity: quantity);
          }
          return item;
        })
        .where((item) => item.quantity > 0)
        .toList();

    state = AsyncData(current.copyWith(items: updatedItems));

    try {
      final updated =
          await ref.read(cartRepositoryProvider).updateQuantity(itemId, quantity);
      state = AsyncData(updated);
      return true;
    } catch (e) {
      lastErrorMessage = AppFailure.from(e).message;
      state = AsyncData(current);
      return false;
    }
  }

  /// Updates rental duration in days for a rental cart item.
  Future<bool> updateRentalDays(String itemId, int rentalDays) async {
    final current = state.valueOrNull;
    if (current == null) return false;
    lastErrorMessage = null;

    final days = rentalDays > 0 ? rentalDays : 1;
    final updatedItems = current.items.map((item) {
      if (item.id == itemId) {
        return item.copyWith(rentalDays: days);
      }
      return item;
    }).toList();

    state = AsyncData(current.copyWith(items: updatedItems));

    try {
      final updated = await ref
          .read(cartRepositoryProvider)
          .updateRentalDays(itemId, days);
      state = AsyncData(updated);
      return true;
    } catch (e) {
      lastErrorMessage = AppFailure.from(e).message;
      state = AsyncData(current);
      return false;
    }
  }

  /// Removes an item from the cart.
  Future<bool> removeItem(String itemId) async {
    final current = state.valueOrNull;
    if (current == null) return false;
    lastErrorMessage = null;

    final updatedItems =
        current.items.where((item) => item.id != itemId).toList();
    state = AsyncData(current.copyWith(items: updatedItems));

    try {
      final updated =
          await ref.read(cartRepositoryProvider).removeItem(itemId);
      state = AsyncData(updated);
      return true;
    } catch (e) {
      lastErrorMessage = AppFailure.from(e).message;
      state = AsyncData(current);
      return false;
    }
  }

  /// Clears all items in the cart.
  Future<bool> clearCart() async {
    final current = state.valueOrNull;
    if (current == null) return false;
    lastErrorMessage = null;

    state = const AsyncData(CartFeedData(items: []));

    try {
      final updated = await ref.read(cartRepositoryProvider).clearCart();
      state = AsyncData(updated);
      return true;
    } catch (e) {
      lastErrorMessage = AppFailure.from(e).message;
      state = AsyncData(current);
      return false;
    }
  }
}
