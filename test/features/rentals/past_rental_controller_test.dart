import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/rentals/data/repositories/mock_rentals_repository.dart';
import 'package:tknowage/features/rentals/data/repositories/rentals_repository_provider.dart';
import 'package:tknowage/features/rentals/presentation/providers/past_rental_controller.dart';

void main() {
  group('PastRentalController Tests', () {
    test('initial build loads past rental details for query', () async {
      final container = ProviderContainer(
        overrides: [
          rentalsRepositoryProvider.overrideWithValue(
            const MockRentalsRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      const query = PastRentalQuery(bookTitle: 'The Great Gatsby');
      final details =
          await container.read(pastRentalControllerProvider(query).future);

      expect(details.bookTitle, 'The Great Gatsby');
      expect(details.author, 'F. Scott Fitzgerald');
      expect(details.totalPaid, '\$3.00');
      expect(details.timeline, isNotEmpty);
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

      const query = PastRentalQuery(bookTitle: 'The Great Gatsby');
      await container.read(pastRentalControllerProvider(query).future);

      await container
          .read(pastRentalControllerProvider(query).notifier)
          .refresh();

      final state =
          container.read(pastRentalControllerProvider(query)).value;
      expect(state, isNotNull);
      expect(state!.bookTitle, 'The Great Gatsby');
    });

    test('rentAgain and submitReview complete successfully', () async {
      final container = ProviderContainer(
        overrides: [
          rentalsRepositoryProvider.overrideWithValue(
            const MockRentalsRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      const query = PastRentalQuery(
        rentalId: 'rental-2',
        bookTitle: 'The Great Gatsby',
      );
      await container.read(pastRentalControllerProvider(query).future);

      await expectLater(
        container
            .read(pastRentalControllerProvider(query).notifier)
            .rentAgain(),
        completes,
      );

      await expectLater(
        container
            .read(pastRentalControllerProvider(query).notifier)
            .submitReview(5, 'Incredible read!'),
        completes,
      );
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

      const query = PastRentalQuery(bookTitle: 'The Great Gatsby');
      expect(
        () => container.read(pastRentalControllerProvider(query).future),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
