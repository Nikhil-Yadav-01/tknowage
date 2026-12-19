import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/returns/data/repositories/mock_returns_repository.dart';
import 'package:tknowage/features/returns/data/repositories/returns_repository_provider.dart';
import 'package:tknowage/features/returns/presentation/providers/return_book_controller.dart';

void main() {
  group('ReturnBookController Tests', () {
    test('initial build loads return order for query', () async {
      final container = ProviderContainer(
        overrides: [
          returnsRepositoryProvider.overrideWithValue(
            const MockReturnsRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      const query = ReturnBookQuery(bookTitle: 'The Midnight Library');
      final order =
          await container.read(returnBookControllerProvider(query).future);

      expect(order.bookTitle, 'The Midnight Library');
      expect(order.selectedMethod, ReturnMethod.cafeDrop);
      expect(order.partnerCafeName, 'Blue Bottle, Soho');
    });

    test('selectMethod updates selected return method in state', () async {
      final container = ProviderContainer(
        overrides: [
          returnsRepositoryProvider.overrideWithValue(
            const MockReturnsRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      const query = ReturnBookQuery(bookTitle: 'The Midnight Library');
      await container.read(returnBookControllerProvider(query).future);

      container
          .read(returnBookControllerProvider(query).notifier)
          .selectMethod(ReturnMethod.homePickup);

      final updated =
          container.read(returnBookControllerProvider(query)).value;
      expect(updated?.selectedMethod, ReturnMethod.homePickup);
    });

    test('confirmReturn completes successfully', () async {
      final container = ProviderContainer(
        overrides: [
          returnsRepositoryProvider.overrideWithValue(
            const MockReturnsRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      const query = ReturnBookQuery(bookTitle: 'The Midnight Library');
      await container.read(returnBookControllerProvider(query).future);

      await expectLater(
        container
            .read(returnBookControllerProvider(query).notifier)
            .confirmReturn(),
        completes,
      );
    });

    test('refresh reloads return order data', () async {
      final container = ProviderContainer(
        overrides: [
          returnsRepositoryProvider.overrideWithValue(
            const MockReturnsRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      const query = ReturnBookQuery(bookTitle: 'The Midnight Library');
      await container.read(returnBookControllerProvider(query).future);

      await container
          .read(returnBookControllerProvider(query).notifier)
          .refresh();

      final state =
          container.read(returnBookControllerProvider(query)).value;
      expect(state, isNotNull);
      expect(state!.bookTitle, 'The Midnight Library');
    });

    test('emits AsyncError when repository throws', () async {
      final container = ProviderContainer(
        overrides: [
          returnsRepositoryProvider.overrideWithValue(
            const MockReturnsRepository(scenario: MockScenario.forceError),
          ),
        ],
      );
      addTearDown(container.dispose);

      const query = ReturnBookQuery(bookTitle: 'The Midnight Library');
      expect(
        () => container.read(returnBookControllerProvider(query).future),
        throwsA(isA<ServerFailure>()),
      );
    });

    test(
        'blocks Home Pickup selection and confirmation without active paid membership',
        () async {
      final container = ProviderContainer(
        overrides: [
          returnsRepositoryProvider.overrideWithValue(
            const MockReturnsRepository(hasActivePaidMembership: false),
          ),
        ],
      );
      addTearDown(container.dispose);

      const query = ReturnBookQuery(bookTitle: 'The Midnight Library');
      final initial =
          await container.read(returnBookControllerProvider(query).future);
      expect(initial.isHomePickupAllowed, isFalse);

      final notifier =
          container.read(returnBookControllerProvider(query).notifier);
      final selected = notifier.selectMethod(ReturnMethod.homePickup);

      expect(selected, isFalse);
      expect(
        container.read(returnBookControllerProvider(query)).value?.selectedMethod,
        ReturnMethod.cafeDrop,
      );
    });
  });
}
