import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/features/home/data/repositories/mock_home_repository.dart';

void main() {
  group('MockHomeRepository Tests', () {
    late MockHomeRepository repository;

    setUp(() {
      repository = MockHomeRepository(latency: Duration.zero);
    });

    test('getHomeFeed returns well-formed data', () async {
      final feed = await repository.getHomeFeed();

      expect(feed.dashboardItems.length, 4);
      expect(feed.trendingBooks.length, 3);
      expect(feed.partnerCafes.length, 2);
      expect(feed.affordableBooks.length, 4);
      expect(feed.communityBooks.length, 2);
      expect(feed.favoriteTrendingIndices.contains(0), isTrue);
    });

    test('toggleFavoriteTrending toggles favorite index state', () async {
      // Index 0 starts as favorite
      await repository.toggleFavoriteTrending(0);
      var feed = await repository.getHomeFeed();
      expect(feed.favoriteTrendingIndices.contains(0), isFalse);

      // Toggle again adds it back
      await repository.toggleFavoriteTrending(0);
      feed = await repository.getHomeFeed();
      expect(feed.favoriteTrendingIndices.contains(0), isTrue);

      // Toggle index 1 adds it
      await repository.toggleFavoriteTrending(1);
      feed = await repository.getHomeFeed();
      expect(feed.favoriteTrendingIndices.contains(1), isTrue);
    });

    test('forceError throws SocketException', () async {
      final errorRepo = MockHomeRepository(
        latency: Duration.zero,
        scenario: MockScenario.forceError,
      );
      expect(() => errorRepo.getHomeFeed(), throwsException);
    });

    test('forceEmpty returns empty collections', () async {
      final emptyRepo = MockHomeRepository(
        latency: Duration.zero,
        scenario: MockScenario.forceEmpty,
      );
      final feed = await emptyRepo.getHomeFeed();
      expect(feed.dashboardItems, isEmpty);
      expect(feed.trendingBooks, isEmpty);
      expect(feed.partnerCafes, isEmpty);
    });
  });
}
