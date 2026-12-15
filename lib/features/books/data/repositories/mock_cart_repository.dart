import 'dart:math';

import '../../../../core/constants/app_network_images.dart';
import '../../../../core/constants/mock_scenario.dart';
import '../../../../core/errors/app_failure.dart';
import '../../domain/models/cart_feed_data.dart';
import '../../domain/models/cart_item.dart';
import '../../domain/repositories/cart_repository.dart';

export '../../../../core/constants/mock_scenario.dart';

/// Concrete mock implementation of [CartRepository] supporting realistic simulation.
class MockCartRepository implements CartRepository {
  final Duration simulatedDelay;
  final MockScenario scenario;
  final bool shouldThrow;
  final bool returnEmpty;
  final List<CartItem>? initialItems;

  MockCartRepository({
    this.simulatedDelay = Duration.zero,
    this.scenario = MockScenario.normal,
    this.shouldThrow = false,
    this.returnEmpty = false,
    this.initialItems,
  });

  static const List<CartItem> defaultCartItems = [
    CartItem(
      id: 'cart-item-1',
      listingId: 1,
      transactionTypeId: 2,
      bookId: 'book-atomic-habits',
      title: 'Atomic Habits',
      author: 'James Clear',
      coverImageUrl: AppNetworkImages.bookAtomicHabits,
      unitPrice: 15.0,
      quantity: 1,
      rentalDays: 7,
      isRental: true,
      stockQuantity: 5,
    ),
  ];

  late final List<CartItem> _items = List.of(initialItems ?? defaultCartItems);

  @override
  Future<CartFeedData> getCart({
    String? initialTitle,
    double? initialPrice,
    bool? isRental,
    String? author,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Unable to load cart. Please check your connection and try again.',
      );
    }

    if (returnEmpty || scenario == MockScenario.forceEmpty) {
      return const CartFeedData(items: []);
    }

    if (scenario == MockScenario.randomSimulation) {
      final double randomVal = Random().nextDouble();
      if (randomVal < 0.25) {
        throw const NetworkFailure(
          'Simulated network timeout. Tap Try Again to reconnect.',
        );
      } else if (randomVal < 0.40) {
        return const CartFeedData(items: []);
      }
    }

    // If an initial book was passed and isn't in cart yet, customize or add it
    if (initialTitle != null && initialTitle.isNotEmpty) {
      final existingIndex = _items.indexWhere(
        (i) => i.title.toLowerCase() == initialTitle.toLowerCase(),
      );
      if (existingIndex >= 0) {
        _items[existingIndex] = _items[existingIndex].copyWith(
          unitPrice: initialPrice ?? _items[existingIndex].unitPrice,
          isRental: isRental ?? _items[existingIndex].isRental,
          author: (author != null && author.isNotEmpty)
              ? author
              : _items[existingIndex].author,
        );
      } else {
        _items.insert(
          0,
          CartItem(
            id: 'cart-item-${DateTime.now().millisecondsSinceEpoch}',
            bookId: 'book-${initialTitle.toLowerCase().replaceAll(' ', '-')}',
            title: initialTitle,
            author: (author != null && author.isNotEmpty) ? author : 'Various',
            coverImageUrl: AppNetworkImages.coverForTitle(initialTitle),
            unitPrice: initialPrice ?? 349.0,
            quantity: 1,
            rentalDays: (isRental ?? false) ? 7 : 0,
            isRental: isRental ?? false,
          ),
        );
      }
    }

    return CartFeedData(
      items: List.unmodifiable(_items),
      deliveryFee: _items.isEmpty ? 0.0 : 0.0,
      discount: 0.0,
    );
  }

  @override
  Future<CartFeedData> updateQuantity(String itemId, int quantity) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    if (shouldThrow) {
      throw const ServerFailure('Failed to update item quantity.');
    }

    final index = _items.indexWhere((i) => i.id == itemId);
    if (index >= 0) {
      if (quantity <= 0) {
        _items.removeAt(index);
      } else {
        final current = _items[index];
        final stock = current.stockQuantity;
        if (stock != null && quantity > current.quantity && quantity > stock) {
          throw ValidationFailure(
            stock <= 0
                ? 'This book is currently out of stock.'
                : 'Only $stock copy${stock == 1 ? '' : 's'} available in stock.',
          );
        }
        _items[index] = current.copyWith(quantity: quantity);
      }
    }

    return CartFeedData(items: List.unmodifiable(_items));
  }

  @override
  Future<CartFeedData> updateRentalDays(String itemId, int rentalDays) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    if (shouldThrow) {
      throw const ServerFailure('Failed to update rental duration.');
    }

    final index = _items.indexWhere((i) => i.id == itemId);
    if (index >= 0) {
      _items[index] = _items[index].copyWith(
        rentalDays: rentalDays > 0 ? rentalDays : 1,
      );
    }

    return CartFeedData(items: List.unmodifiable(_items));
  }

  @override
  Future<CartFeedData> removeItem(String itemId) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    if (shouldThrow) {
      throw const ServerFailure('Failed to remove item from cart.');
    }

    _items.removeWhere((i) => i.id == itemId);
    return CartFeedData(items: List.unmodifiable(_items));
  }

  @override
  Future<CartFeedData> clearCart() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    if (shouldThrow) {
      throw const ServerFailure('Failed to clear cart.');
    }

    _items.clear();
    return const CartFeedData(items: []);
  }
}
