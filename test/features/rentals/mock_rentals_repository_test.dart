import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/rentals/data/repositories/mock_rentals_repository.dart';

void main() {
  group('MockRentalsRepository Tests', () {
    test('getRentalHistory returns default feed items', () async {
      const repo = MockRentalsRepository();
      final feed = await repo.getRentalHistory();

      expect(feed.rentals.length, 4);
      expect(feed.selectedFilter, 'All');
      expect(feed.searchQuery, '');
      expect(feed.isEmpty, false);
      expect(feed.filteredRentals.length, 4);
    });

    test('getRentals returns flat list of rental items', () async {
      const repo = MockRentalsRepository();
      final rentals = await repo.getRentals();

      expect(rentals.length, 4);
      expect(rentals.any((r) => r.title == 'Atomic Habits'), true);
      expect(rentals.any((r) => r.title == 'The Great Gatsby'), true);
    });

    test('getRentalHistory throws ServerFailure on shouldThrow or forceError',
        () async {
      const throwingRepo = MockRentalsRepository(shouldThrow: true);
      expect(
        () => throwingRepo.getRentalHistory(),
        throwsA(isA<ServerFailure>()),
      );

      const forcedRepo = MockRentalsRepository(
        scenario: MockScenario.forceError,
      );
      expect(
        () => forcedRepo.getRentalHistory(),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('getRentalHistory returns empty feed on returnEmpty or forceEmpty',
        () async {
      const emptyRepo = MockRentalsRepository(returnEmpty: true);
      final emptyFeed = await emptyRepo.getRentalHistory();
      expect(emptyFeed.isEmpty, true);
      expect(emptyFeed.rentals, isEmpty);

      const forcedEmptyRepo = MockRentalsRepository(
        scenario: MockScenario.forceEmpty,
      );
      final forcedFeed = await forcedEmptyRepo.getRentalHistory();
      expect(forcedFeed.isEmpty, true);
    });

    test('RentalHistoryFeedData filteredRentals filters by status and query',
        () async {
      const repo = MockRentalsRepository();
      final feed = await repo.getRentalHistory();

      // Filter by Active status
      final activeOnly = feed.copyWith(selectedFilter: 'Active');
      expect(activeOnly.filteredRentals.length, 1);
      expect(activeOnly.filteredRentals.first.title, 'Atomic Habits');

      // Filter by Completed status
      final completedOnly = feed.copyWith(selectedFilter: 'Completed');
      expect(completedOnly.filteredRentals.length, 2);

      // Search query filtering
      final searched = feed.copyWith(searchQuery: 'Dune');
      expect(searched.filteredRentals.length, 1);
      expect(searched.filteredRentals.first.author, 'Frank Herbert');

      // Search + Filter combined
      final searchAndFilter = feed.copyWith(
        selectedFilter: 'Late',
        searchQuery: 'Dune',
      );
      expect(searchAndFilter.filteredRentals.length, 1);

      final noMatch = feed.copyWith(
        selectedFilter: 'Active',
        searchQuery: 'Dune',
      );
      expect(noMatch.filteredRentals, isEmpty);
    });

    test('getActiveRentalDetails returns default details', () async {
      const repo = MockRentalsRepository();
      final details = await repo.getActiveRentalDetails(rentalId: 'atomic-habits');

      expect(details.bookTitle, 'Atomic Habits');
      expect(details.author, 'James Clear');
      expect(details.cafeName, 'The Coffee Cup Cafe');
      expect(details.totalPaid, '\u00A340.50');
      expect(details.categories, contains('Self-Help'));
    });

    test('getActiveRentalDetails throws ServerFailure on forceError', () async {
      const errorRepo = MockRentalsRepository(
        scenario: MockScenario.forceError,
      );
      expect(
        () => errorRepo.getActiveRentalDetails(rentalId: 'atomic-habits'),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('getPastRentalDetails returns default details', () async {
      const repo = MockRentalsRepository();
      final details = await repo.getPastRentalDetails();

      expect(details.bookTitle, 'The Psychology of Money');
      expect(details.author, 'Morgan Housel');
      expect(details.cafeName, 'Blue Tokai Coffee Roasters');
      expect(details.totalPaid, '\u20B9249');
      expect(details.timeline.length, 3);
    });

    test('getPastRentalDetails matches title from catalog', () async {
      const repo = MockRentalsRepository();
      final details = await repo.getPastRentalDetails(
        bookTitle: 'The Great Gatsby',
      );

      expect(details.bookTitle, 'The Great Gatsby');
      expect(details.author, 'F. Scott Fitzgerald');
      expect(details.totalPaid, '\$3.00');
    });

    test('getPastRentalDetails throws ServerFailure on forceError', () async {
      const errorRepo = MockRentalsRepository(
        scenario: MockScenario.forceError,
      );
      expect(
        () => errorRepo.getPastRentalDetails(),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('submitRentalReview and rentAgain complete successfully', () async {
      const repo = MockRentalsRepository();
      await expectLater(
        repo.submitRentalReview(
          rentalId: 'rental-1',
          rating: 5,
          review: 'Great book!',
        ),
        completes,
      );

      await expectLater(
        repo.rentAgain(
          rentalId: 'rental-1',
          bookTitle: 'Atomic Habits',
        ),
        completes,
      );
    });
  });
}
