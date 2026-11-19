import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/books/data/repositories/checkout_repository_provider.dart';
import 'package:tknowage/features/books/data/repositories/mock_checkout_repository.dart';
import 'package:tknowage/features/books/presentation/providers/checkout_controller.dart';

void main() {
  group('CheckoutController Tests', () {
    test('initial state is null', () {
      final container = ProviderContainer(
        overrides: [
          checkoutRepositoryProvider.overrideWithValue(MockCheckoutRepository()),
        ],
      );
      addTearDown(container.dispose);

      final state = container.read(checkoutControllerProvider);
      expect(state.value, isNull);
    });

    test('placeOrder successfully creates order and updates state', () async {
      final container = ProviderContainer(
        overrides: [
          checkoutRepositoryProvider.overrideWithValue(MockCheckoutRepository()),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(checkoutControllerProvider.notifier);
      final order = await notifier.placeOrder(
        bookTitle: 'Atomic Habits',
        total: 105.0,
        isRental: true,
        fullName: 'Jane Doe',
        mobile: '9876543210',
        deliveryAddress: '123 Baker St',
      );

      expect(order.bookTitle, 'Atomic Habits');
      final state = container.read(checkoutControllerProvider);
      expect(state.hasValue, true);
      expect(state.value!.orderId, order.orderId);
    });

    test('reset clears order state back to null', () async {
      final container = ProviderContainer(
        overrides: [
          checkoutRepositoryProvider.overrideWithValue(MockCheckoutRepository()),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(checkoutControllerProvider.notifier);
      await notifier.placeOrder(
        bookTitle: 'Atomic Habits',
        total: 105.0,
        isRental: true,
        fullName: 'Jane Doe',
        mobile: '9876543210',
        deliveryAddress: '123 Baker St',
      );

      expect(container.read(checkoutControllerProvider).value, isNotNull);

      notifier.reset();
      expect(container.read(checkoutControllerProvider).value, isNull);
    });

    test('transitions to AsyncError when repository throws', () async {
      final container = ProviderContainer(
        overrides: [
          checkoutRepositoryProvider.overrideWithValue(
            MockCheckoutRepository(shouldThrow: true),
          ),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(checkoutControllerProvider.notifier);

      expect(
        () => notifier.placeOrder(
          bookTitle: 'Atomic Habits',
          total: 105.0,
          isRental: true,
          fullName: 'Jane Doe',
          mobile: '9876543210',
          deliveryAddress: '123 Baker St',
        ),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
