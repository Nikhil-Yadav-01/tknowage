import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/rentals/data/repositories/mock_rentals_repository.dart';
import 'package:tknowage/features/rentals/data/repositories/rentals_repository_provider.dart';
import 'package:tknowage/features/rentals/presentation/providers/active_rental_controller.dart';

void main() {
  group('ActiveRentalController Tests', () {
    test('initial state loads active rental details successfully', () async {
      final container = ProviderContainer(
        overrides: [
          rentalsRepositoryProvider.overrideWithValue(
            const MockRentalsRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final state = await container.read(
        activeRentalControllerProvider('atomic-habits').future,
      );

      expect(state.rentalId, 'atomic-habits');
      expect(state.bookTitle, 'Atomic Habits');
      expect(state.author, 'James Clear');
      expect(state.cafeName, 'The Coffee Cup Cafe');
      expect(state.totalPaid, '\u00A340.50');
    });

    test('refresh reloads details successfully', () async {
      final container = ProviderContainer(
        overrides: [
          rentalsRepositoryProvider.overrideWithValue(
            const MockRentalsRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(
        activeRentalControllerProvider('atomic-habits').future,
      );

      await container
          .read(activeRentalControllerProvider('atomic-habits').notifier)
          .refresh();

      final state = container
          .read(activeRentalControllerProvider('atomic-habits'))
          .value;
      expect(state, isNotNull);
      expect(state!.bookTitle, 'Atomic Habits');
    });

    test('emits AsyncError when repository throws', () async {
      final container = ProviderContainer(
        overrides: [
          rentalsRepositoryProvider.overrideWithValue(
            const MockRentalsRepository(scenario: MockScenario.forceError),
          ),
        ],
      );
      addTearDown(container.dispose);

      expect(
        () => container.read(
          activeRentalControllerProvider('atomic-habits').future,
        ),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
