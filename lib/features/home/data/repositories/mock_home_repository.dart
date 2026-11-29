import 'dart:io';
import 'dart:math';

import '../../../../core/constants/app_network_images.dart';
import '../../../../core/constants/mock_scenario.dart';
import '../../../../core/utils/app_formatters.dart';
import '../../domain/models/affordable_book.dart';
import '../../domain/models/book_item.dart';
import '../../domain/models/cafe_item.dart';
import '../../domain/models/community_book.dart';
import '../../domain/models/dashboard_item.dart';
import '../../domain/models/home_feed_data.dart';
import '../../domain/repositories/home_repository.dart';

export '../../../../core/constants/mock_scenario.dart';

/// Concrete mock implementation of [HomeRepository].
///
/// Simulates realistic network delay and provides an in-memory mutable state for testing/offline use.
class MockHomeRepository implements HomeRepository {
  final Duration latency;
  final MockScenario scenario;
  final Set<int> _favorites = {0};

  MockHomeRepository({
    this.latency = const Duration(milliseconds: 900),
    this.scenario = MockScenario.normal,
  });

  @override
  Future<HomeFeedData> getHomeFeed() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }

    switch (scenario) {
      case MockScenario.forceError:
        throw const SocketException(
          'Simulated network error: Failed to connect to server.',
        );
      case MockScenario.forceEmpty:
        return const HomeFeedData(
          dashboardItems: [],
          trendingBooks: [],
          partnerCafes: [],
          affordableBooks: [],
          communityBooks: [],
          favoriteTrendingIndices: {},
        );
      case MockScenario.randomSimulation:
        final double randomVal = Random().nextDouble();
        if (randomVal < 0.25) {
          throw const SocketException(
            'Simulated network timeout. Tap Retry to reconnect.',
          );
        } else if (randomVal < 0.40) {
          return const HomeFeedData(
            dashboardItems: [],
            trendingBooks: [],
            partnerCafes: [],
            affordableBooks: [],
            communityBooks: [],
            favoriteTrendingIndices: {},
          );
        }
        break;
      case MockScenario.normal:
        break;
    }

    return HomeFeedData(
      dashboardItems: const [
        DashboardItem(
          title: 'Books Rented',
          value: '2',
          type: DashboardItemType.rented,
        ),
        DashboardItem(
          title: 'Active Rental',
          value: '1',
          type: DashboardItemType.active,
        ),
        DashboardItem(
          title: 'Books Listed',
          value: '3',
          type: DashboardItemType.listed,
        ),
        DashboardItem(
          title: 'Earnings',
          value: '${AppFormatters.rupeeSymbol}1,250',
          type: DashboardItemType.earnings,
        ),
      ],
      trendingBooks: const [
        BookItem(
          listingId: 101,
          title: 'Modern Tech Trends',
          author: 'Sarah Jenkins',
          imageUrl: AppNetworkImages.bookModernTech,
          buyPrice: 399.0,
          rentPrice: 20.0,
        ),
        BookItem(
          listingId: 102,
          title: 'The Psychology of Money',
          author: 'Morgan Housel',
          imageUrl: AppNetworkImages.bookPsychologyOfMoney,
          buyPrice: 299.0,
          rentPrice: 15.0,
        ),
        BookItem(
          listingId: 103,
          title: 'Atomic Habits',
          author: 'James Clear',
          imageUrl: AppNetworkImages.bookAtomicHabits,
          buyPrice: 349.0,
          rentPrice: 15.0,
        ),
      ],
      partnerCafes: const [
        CafeItem(
          name: 'The Coffee Cup',
          address: '1.2 km \u2022 Koramangala 5th Block',
          rating: '4.8',
          books: '120+ Books',
          badge: 'Open Now',
          imageUrl: AppNetworkImages.cafeCoffeeCup,
          latitude: 12.9352,
          longitude: 77.6245,
        ),
        CafeItem(
          name: 'Blue Tokai Books',
          address: '2.5 km \u2022 Indiranagar',
          rating: '4.9',
          books: '300+ Books',
          badge: 'Member Favorite',
          imageUrl: AppNetworkImages.cafeBlueTokaiBooks,
          latitude: 12.9784,
          longitude: 77.6408,
        ),
      ],
      affordableBooks: const [
        AffordableBook(
          listingId: 103,
          title: 'Atomic Habits',
          price: '${AppFormatters.rupeeSymbol}39',
          imageUrl: AppNetworkImages.bookAtomicHabits,
          numericPrice: 39.0,
        ),
        AffordableBook(
          listingId: 104,
          title: 'Deep Work',
          price: '${AppFormatters.rupeeSymbol}45',
          imageUrl: AppNetworkImages.bookDeepWork,
          numericPrice: 45.0,
        ),
        AffordableBook(
          listingId: 105,
          title: '1984',
          price: '${AppFormatters.rupeeSymbol}29',
          imageUrl: AppNetworkImages.book1984,
          numericPrice: 29.0,
        ),
        AffordableBook(
          listingId: 106,
          title: 'Think & Grow Rich',
          price: '${AppFormatters.rupeeSymbol}49',
          imageUrl: AppNetworkImages.bookThinkAndGrowRich,
          numericPrice: 49.0,
        ),
      ],
      communityBooks: const [
        CommunityBook(
          title: 'Circe',
          author: 'Madeline Miller',
          owner: 'Rahul S.',
          initials: 'RS',
          price: '${AppFormatters.rupeeSymbol}80 / week',
          imageUrl: AppNetworkImages.bookCirce,
        ),
        CommunityBook(
          title: 'SPQR: A History of Ancient Rome',
          author: 'Mary Beard',
          owner: 'Ananya K.',
          initials: 'AK',
          price: '${AppFormatters.rupeeSymbol}120 / week',
          imageUrl: AppNetworkImages.bookSpqr,
        ),
      ],
      favoriteTrendingIndices: Set<int>.from(_favorites),
      continueReadingBook: const BookItem(
        listingId: 102,
        title: 'The Psychology of Money',
        author: 'Morgan Housel',
        imageUrl:
            'https://lh3.googleusercontent.com/aida-public/AB6AXuBxropy0E8BZJq37A62UHd0Rnjn0ZnOsSxAP0GLEh7pp-Edto0iT8DVFIvBXe9hofrpewhXK1ZvfR6ibSv5I41EEgbrCxw9ieSmpNv9SCKqJT14FW0FsSIhUmmT3nS95RfIwtYMStzP3SGwXZPx1RSNTlVKrf6beGqDhTZCHQqs1uy6qjmijU_So3WMHhV_fwgXzG07E0zdqIrR-GqSGTNAYTgLDYYh3vpPNEb107jcWKjQEcHSvBnxfnvDL_YXyCm8WGdWQUkPrrI3',
        buyPrice: 299.0,
        rentPrice: 15.0,
      ),
    );
  }

  @override
  Future<void> toggleFavoriteTrending(int index) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    if (_favorites.contains(index)) {
      _favorites.remove(index);
    } else {
      _favorites.add(index);
    }
  }
}
