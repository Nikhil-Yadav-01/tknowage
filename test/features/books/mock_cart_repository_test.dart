import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/books/data/repositories/mock_cart_repository.dart';

void main() {
  group('MockCartRepository Tests', () {
    test('getCart returns default cart items', () async {
      final repo = MockCartRepository();
      final cart = await repo.getCart();

      expect(cart.items.isNotEmpty, true);
      expect(cart.items.first.title, 'Atomic Habits');
      expect(cart.items.first.isRental, true);
      expect(cart.total, greaterThan(0));
    });

    test('getCart with initial book seeds the item into the cart', () async {
      final repo = MockCartRepository();
      final cart = await repo.getCart(
        initialTitle: 'Clean Code',
        initialPrice: 450,
        isRental: false,
        author: 'Robert C. Martin',
      );

      expect(cart.items.any((i) => i.title == 'Clean Code'), true);
      final item = cart.items.firstWhere((i) => i.title == 'Clean Code');
      expect(item.unitPrice, 450);
      expect(item.isRental, false);
      expect(item.author, 'Robert C. Martin');
    });

    test('updateQuantity updates item quantity and recalculates totals', () async {
      final repo = MockCartRepository();
      final initial = await repo.getCart();
      final itemId = initial.items.first.id;

      final updated = await repo.updateQuantity(itemId, 3);
      expect(updated.items.firstWhere((i) => i.id == itemId).quantity, 3);

      final removed = await repo.updateQuantity(itemId, 0);
      expect(removed.items.any((i) => i.id == itemId), false);
    });

    test('updateRentalDays updates rental duration', () async {
      final repo = MockCartRepository();
      final initial = await repo.getCart();
      final itemId = initial.items.first.id;

      final updated = await repo.updateRentalDays(itemId, 14);
      expect(updated.items.firstWhere((i) => i.id == itemId).rentalDays, 14);
    });

    test('removeItem removes specific item from cart', () async {
      final repo = MockCartRepository();
      final initial = await repo.getCart();
      final itemId = initial.items.first.id;

      final updated = await repo.removeItem(itemId);
      expect(updated.items.any((i) => i.id == itemId), false);
    });

    test('clearCart empties the cart', () async {
      final repo = MockCartRepository();
      await repo.getCart();

      final cleared = await repo.clearCart();
      expect(cleared.items, isEmpty);
      expect(cleared.total, 0.0);
    });

    test('throws ServerFailure on error scenario or shouldThrow', () async {
      final repo = MockCartRepository(shouldThrow: true);

      expect(() => repo.getCart(), throwsA(isA<ServerFailure>()));
      expect(() => repo.updateQuantity('item-1', 2), throwsA(isA<ServerFailure>()));
      expect(() => repo.removeItem('item-1'), throwsA(isA<ServerFailure>()));
      expect(() => repo.clearCart(), throwsA(isA<ServerFailure>()));

      final forcedRepo = MockCartRepository(scenario: MockScenario.forceError);
      expect(() => forcedRepo.getCart(), throwsA(isA<ServerFailure>()));
    });

    test('returns empty CartFeedData when returnEmpty or forceEmpty is set', () async {
      final emptyRepo = MockCartRepository(returnEmpty: true);
      final cart = await emptyRepo.getCart();
      expect(cart.items, isEmpty);

      final forcedEmptyRepo = MockCartRepository(scenario: MockScenario.forceEmpty);
      final forcedCart = await forcedEmptyRepo.getCart();
      expect(forcedCart.items, isEmpty);
    });
  });
}
