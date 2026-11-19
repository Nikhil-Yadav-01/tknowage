import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/books/data/repositories/cart_repository_provider.dart';
import 'package:tknowage/features/books/data/repositories/mock_cart_repository.dart';
import 'package:tknowage/features/books/presentation/providers/cart_controller.dart';

void main() {
  group('CartController Tests', () {
    test('initial build resolves with CartFeedData', () async {
      final container = ProviderContainer(
        overrides: [
          cartRepositoryProvider.overrideWithValue(
            MockCartRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      const query = CartInitialQuery(
        bookTitle: 'Atomic Habits',
        price: 15.0,
        isRental: true,
      );

      final state = await container.read(cartControllerProvider(query).future);
      expect(state.items.isNotEmpty, true);
      expect(state.items.first.title, 'Atomic Habits');
    });

    test('updateQuantity updates item quantity and state', () async {
      final container = ProviderContainer(
        overrides: [
          cartRepositoryProvider.overrideWithValue(
            MockCartRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      const query = CartInitialQuery(bookTitle: 'Atomic Habits', price: 15.0);
      final notifier = container.read(cartControllerProvider(query).notifier);

      final initial = await container.read(cartControllerProvider(query).future);
      final itemId = initial.items.first.id;

      await notifier.updateQuantity(itemId, 2);
      final updated = container.read(cartControllerProvider(query)).value!;
      expect(updated.items.firstWhere((i) => i.id == itemId).quantity, 2);
    });

    test('updateRentalDays updates duration in state', () async {
      final container = ProviderContainer(
        overrides: [
          cartRepositoryProvider.overrideWithValue(
            MockCartRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      const query = CartInitialQuery(bookTitle: 'Atomic Habits', price: 15.0, isRental: true);
      final notifier = container.read(cartControllerProvider(query).notifier);

      final initial = await container.read(cartControllerProvider(query).future);
      final itemId = initial.items.first.id;

      await notifier.updateRentalDays(itemId, 14);
      final updated = container.read(cartControllerProvider(query)).value!;
      expect(updated.items.firstWhere((i) => i.id == itemId).rentalDays, 14);
    });

    test('removeItem removes item from cart state', () async {
      final container = ProviderContainer(
        overrides: [
          cartRepositoryProvider.overrideWithValue(
            MockCartRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      const query = CartInitialQuery(bookTitle: 'Atomic Habits', price: 15.0);
      final notifier = container.read(cartControllerProvider(query).notifier);

      final initial = await container.read(cartControllerProvider(query).future);
      final itemId = initial.items.first.id;

      await notifier.removeItem(itemId);
      final updated = container.read(cartControllerProvider(query)).value!;
      expect(updated.items.any((i) => i.id == itemId), false);
    });

    test('clearCart empties cart state', () async {
      final container = ProviderContainer(
        overrides: [
          cartRepositoryProvider.overrideWithValue(
            MockCartRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      const query = CartInitialQuery(bookTitle: 'Atomic Habits', price: 15.0);
      final notifier = container.read(cartControllerProvider(query).notifier);

      await container.read(cartControllerProvider(query).future);
      await notifier.clearCart();

      final state = container.read(cartControllerProvider(query)).value!;
      expect(state.items, isEmpty);
    });

    test('refresh reloads cart state', () async {
      final container = ProviderContainer(
        overrides: [
          cartRepositoryProvider.overrideWithValue(
            MockCartRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      const query = CartInitialQuery(bookTitle: 'Atomic Habits', price: 15.0);
      final notifier = container.read(cartControllerProvider(query).notifier);

      await container.read(cartControllerProvider(query).future);
      await notifier.refresh();

      final state = container.read(cartControllerProvider(query));
      expect(state.hasValue, true);
    });

    test('transitions to AsyncError when repository throws', () async {
      final container = ProviderContainer(
        overrides: [
          cartRepositoryProvider.overrideWithValue(
            MockCartRepository(shouldThrow: true),
          ),
        ],
      );
      addTearDown(container.dispose);

      const query = CartInitialQuery(bookTitle: 'Atomic Habits', price: 15.0);

      expect(
        () => container.read(cartControllerProvider(query).future),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
