import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/explore/data/repositories/mock_explore_repository.dart';

void main() {
  group('MockExploreRepository Tests', () {
    late MockExploreRepository repository;

    setUp(() {
      repository = const MockExploreRepository();
    });

    test('getExploreFeed returns default feed items when category is All',
        () async {
      final feed = await repository.getExploreFeed();

      expect(feed.selectedCategory, 'All');
      expect(feed.categories.length, 7);
      expect(feed.trendingBooks.length, 3);
      expect(feed.partnerCafes.length, 2);
      expect(feed.affordableBooks.length, 5);
      expect(feed.searchBooks.length, 2);
      expect(feed.isEmpty, false);
    });

    test('getExploreFeed filters items when Fiction category is selected',
        () async {
      final feed = await repository.getExploreFeed(category: 'Fiction');

      expect(feed.selectedCategory, 'Fiction');
      // Essentialism should be excluded from fiction
      expect(
        feed.trendingBooks.any((b) => b.title == 'Essentialism'),
        false,
      );
      // Fictional affordable books retained
      expect(
        feed.affordableBooks.any((b) => b.title == 'The Alchemist'),
        true,
      );
      expect(
        feed.affordableBooks.any((b) => b.title == 'Start With Why'),
        false,
      );
    });

    test('getExploreFeed filters items when Self-Help category is selected',
        () async {
      final feed = await repository.getExploreFeed(category: 'Self-Help');

      expect(feed.selectedCategory, 'Self-Help');
      expect(
        feed.trendingBooks.any((b) => b.title == 'Atomic Habits'),
        true,
      );
      expect(
        feed.affordableBooks.any((b) => b.title == 'Start With Why'),
        true,
      );
    });

    test('getExploreFeed throws ServerFailure when shouldThrow is true',
        () async {
      const failingRepo = MockExploreRepository(shouldThrow: true);

      expect(
        () => failingRepo.getExploreFeed(),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('getExploreFeed returns empty feed when returnEmpty is true', () async {
      const emptyRepo = MockExploreRepository(returnEmpty: true);

      final feed = await emptyRepo.getExploreFeed();
      expect(feed.isEmpty, true);
      expect(feed.trendingBooks, isEmpty);
      expect(feed.partnerCafes, isEmpty);
      expect(feed.affordableBooks, isEmpty);
    });

    test('getSearchBooks returns filtered matches for search query', () async {
      final results = await repository.getSearchBooks(query: 'Clear');

      expect(results.length, 1);
      expect(results.first.author, 'James Clear');
      expect(results.first.title, 'Atomic Habits');
    });

    test('getSearchBooks throws NetworkFailure when shouldThrow is true',
        () async {
      const failingRepo = MockExploreRepository(shouldThrow: true);

      expect(
        () => failingRepo.getSearchBooks(),
        throwsA(isA<NetworkFailure>()),
      );
    });

    test('getSearchBooks respects MockScenario forceError and forceEmpty',
        () async {
      const errorRepo = MockExploreRepository(
        scenario: MockScenario.forceError,
      );
      expect(
        () => errorRepo.getSearchBooks(),
        throwsA(isA<NetworkFailure>()),
      );

      const emptyRepo = MockExploreRepository(
        scenario: MockScenario.forceEmpty,
      );
      final emptyResults = await emptyRepo.getSearchBooks();
      expect(emptyResults, isEmpty);
    });

    test('toggleSearchFavorite flips favorite flag on matching book', () async {
      MockExploreRepository.resetDynamicBooks();
      const repo = MockExploreRepository();

      final updated = await repo.toggleSearchFavorite('psychology-money');
      expect(updated.isFavorite, true);

      final flippedBack = await repo.toggleSearchFavorite('psychology-money');
      expect(flippedBack.isFavorite, false);
    });

    test('toggleSearchFavorite throws ServerFailure for unknown book id',
        () async {
      const repo = MockExploreRepository();
      expect(
        () => repo.toggleSearchFavorite('non-existent-id'),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
