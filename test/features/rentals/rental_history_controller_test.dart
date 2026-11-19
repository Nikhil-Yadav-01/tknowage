import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/rentals/data/repositories/mock_rentals_repository.dart';
import 'package:tknowage/features/rentals/data/repositories/rentals_repository_provider.dart';
import 'package:tknowage/features/rentals/presentation/providers/rental_history_controller.dart';

void main() {
  group('RentalHistoryController Tests', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer(
        overrides: [
          rentalsRepositoryProvider.overrideWithValue(
            const MockRentalsRepository(),
          ),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('initial build resolves with full rental history feed', () async {
      final feed =
          await container.read(rentalHistoryControllerProvider.future);

      expect(feed.rentals.length, 4);
      expect(feed.selectedFilter, 'All');
      expect(feed.searchQuery, '');
    });

    test('setFilter updates selectedFilter in state', () async {
      await container.read(rentalHistoryControllerProvider.future);

      final notifier =
          container.read(rentalHistoryControllerProvider.notifier);
      notifier.setFilter('Active');

      final state =
          container.read(rentalHistoryControllerProvider).valueOrNull!;
      expect(state.selectedFilter, 'Active');
      expect(state.filteredRentals.length, 1);
      expect(state.filteredRentals.first.title, 'Atomic Habits');
    });

    test('setSearchQuery updates searchQuery in state', () async {
      await container.read(rentalHistoryControllerProvider.future);

      final notifier =
          container.read(rentalHistoryControllerProvider.notifier);
      notifier.setSearchQuery('Gatsby');

      final state =
          container.read(rentalHistoryControllerProvider).valueOrNull!;
      expect(state.searchQuery, 'Gatsby');
      expect(state.filteredRentals.length, 1);
      expect(state.filteredRentals.first.title, 'The Great Gatsby');
    });

    test('refresh reloads feed data successfully', () async {
      await container.read(rentalHistoryControllerProvider.future);

      final notifier =
          container.read(rentalHistoryControllerProvider.notifier);
      notifier.setFilter('Completed');

      await notifier.refresh();

      final state =
          container.read(rentalHistoryControllerProvider).valueOrNull!;
      expect(state.selectedFilter, 'Completed');
      expect(state.filteredRentals.length, 2);
    });

    test('transitions to AsyncError when repository throws on initial build',
        () async {
      final failingContainer = ProviderContainer(
        overrides: [
          rentalsRepositoryProvider.overrideWithValue(
            const MockRentalsRepository(shouldThrow: true),
          ),
        ],
      );
      addTearDown(failingContainer.dispose);

      try {
        await failingContainer.read(rentalHistoryControllerProvider.future);
      } catch (_) {
        // Expected
      }

      final state = failingContainer.read(rentalHistoryControllerProvider);
      expect(state, isA<AsyncError<dynamic>>());
      expect(state.error, isA<ServerFailure>());
    });
  });
}
