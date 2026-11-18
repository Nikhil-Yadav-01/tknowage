import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/books/data/repositories/mock_book_details_repository.dart';

void main() {
  group('MockBookDetailsRepository Tests', () {
    test('getBookDetails returns default Atomic Habits details', () async {
      final repo = MockBookDetailsRepository();
      final book = await repo.getBookDetails('Atomic Habits');

      expect(book.title, 'Atomic Habits');
      expect(book.author, 'James Clear');
      expect(book.buyPrice, 349);
      expect(book.rentPrice, 15);
      expect(book.rating, 4.8);
      expect(book.reviews.isNotEmpty, true);
      expect(book.availabilityLocations.isNotEmpty, true);
    });

    test('getBookDetails with custom title returns populated details', () async {
      final repo = MockBookDetailsRepository();
      final book = await repo.getBookDetails(
        'Deep Work',
        author: 'Cal Newport',
        defaultBuyPrice: 499,
        defaultRentPrice: 25,
      );

      expect(book.title, 'Deep Work');
      expect(book.author, 'Cal Newport');
      expect(book.buyPrice, 499);
      expect(book.rentPrice, 25);
    });

    test('toggleFavorite toggles favorite status', () async {
      final repo = MockBookDetailsRepository();
      final initial = await repo.getBookDetails('Atomic Habits');
      expect(initial.isFavorite, false);

      final toggled = await repo.toggleFavorite(initial.id);
      expect(toggled.isFavorite, true);

      final toggledBack = await repo.toggleFavorite(initial.id);
      expect(toggledBack.isFavorite, false);
    });

    test('addToCart completes without errors', () async {
      final repo = MockBookDetailsRepository();
      await expectLater(
        repo.addToCart('book-1', isRental: false),
        completes,
      );
      await expectLater(
        repo.addToCart('book-1', isRental: true),
        completes,
      );
    });

    test('throws ServerFailure when shouldThrow is true', () async {
      final repo = MockBookDetailsRepository(shouldThrow: true);

      expect(
        () => repo.getBookDetails('Atomic Habits'),
        throwsA(isA<ServerFailure>()),
      );
      expect(
        () => repo.toggleFavorite('book-1'),
        throwsA(isA<ServerFailure>()),
      );
      expect(
        () => repo.addToCart('book-1', isRental: false),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('returns empty details when returnEmpty is true', () async {
      final repo = MockBookDetailsRepository(returnEmpty: true);
      final book = await repo.getBookDetails('Atomic Habits');

      expect(book.id, isEmpty);
      expect(book.title, isEmpty);
      expect(book.reviews, isEmpty);
      expect(book.availabilityLocations, isEmpty);
    });
  });
}
