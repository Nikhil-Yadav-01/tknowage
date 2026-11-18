import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/books/data/repositories/mock_my_books_repository.dart';

void main() {
  group('MockMyBooksRepository Tests', () {
    late MockMyBooksRepository repository;

    setUp(() {
      repository = MockMyBooksRepository();
    });

    test('getMyBooksFeed returns full default collections', () async {
      final feed = await repository.getMyBooksFeed();

      expect(feed.activeBooks.length, 2);
      expect(feed.listedBooks.length, 3);
      expect(feed.purchasedBooks.length, 2);
      expect(feed.historyBooks.length, 4);
      expect(feed.wishlistBooks.length, 4);
      expect(feed.isEmpty, false);
    });

    test('removeFromWishlist removes item from in-memory collection', () async {
      final feedBefore = await repository.getMyBooksFeed();
      final targetBook = feedBefore.wishlistBooks.first;

      await repository.removeFromWishlist(targetBook);

      final feedAfter = await repository.getMyBooksFeed();
      expect(feedAfter.wishlistBooks.length, feedBefore.wishlistBooks.length - 1);
      expect(
        feedAfter.wishlistBooks.any((b) => b.title == targetBook.title),
        false,
      );
    });

    test('removeListing removes item from in-memory collection', () async {
      final feedBefore = await repository.getMyBooksFeed();
      final targetBook = feedBefore.listedBooks.first;

      await repository.removeListing(targetBook);

      final feedAfter = await repository.getMyBooksFeed();
      expect(feedAfter.listedBooks.length, feedBefore.listedBooks.length - 1);
      expect(
        feedAfter.listedBooks.any((b) => b.title == targetBook.title),
        false,
      );
    });

    test('throws ServerFailure when shouldThrow is true', () async {
      final failingRepo = MockMyBooksRepository(shouldThrow: true);

      expect(
        () => failingRepo.getMyBooksFeed(),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('returns empty feed when returnEmpty is true', () async {
      final emptyRepo = MockMyBooksRepository(returnEmpty: true);

      final feed = await emptyRepo.getMyBooksFeed();
      expect(feed.isEmpty, true);
      expect(feed.activeBooks, isEmpty);
      expect(feed.listedBooks, isEmpty);
      expect(feed.purchasedBooks, isEmpty);
      expect(feed.historyBooks, isEmpty);
      expect(feed.wishlistBooks, isEmpty);
    });
  });
}
