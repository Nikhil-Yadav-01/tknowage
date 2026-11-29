import 'dart:math';

import '../../../../core/constants/app_network_images.dart';
import '../../../../core/constants/mock_scenario.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/utils/app_formatters.dart';
import '../../domain/models/explore_affordable_book.dart';
import '../../domain/models/explore_book.dart';
import '../../domain/models/explore_cafe_item.dart';
import '../../domain/models/explore_feed_data.dart';
import '../../domain/models/explore_filter.dart';
import '../../domain/models/search_book_item.dart';
import '../../domain/repositories/explore_repository.dart';

export '../../../../core/constants/mock_scenario.dart';

/// Mock implementation of [ExploreRepository] for offline preview and automated testing.
class MockExploreRepository implements ExploreRepository {
  final Duration simulatedDelay;
  final MockScenario scenario;
  final bool shouldThrow;
  final bool returnEmpty;

  const MockExploreRepository({
    this.simulatedDelay = Duration.zero,
    this.scenario = MockScenario.normal,
    this.shouldThrow = false,
    this.returnEmpty = false,
  });

  static const List<String> defaultCategories = [
    'All',
    'Fiction',
    'Self-Help',
    'Business',
    'Technology',
    'Manga',
    'History',
  ];

  static const List<ExploreBook> allTrendingBooks = [
    ExploreBook(
      listingId: 201,
      title: 'Atomic Habits',
      author: 'James Clear',
      rentPrice: '${AppFormatters.rupeeSymbol}12/day',
      rating: '4.9',
      rentals: '2.4k rentals',
      imageUrl: AppNetworkImages.bookAtomicHabits,
      numericRentPrice: 12.0,
    ),
    ExploreBook(
      listingId: 202,
      title: 'The Psychology of Money',
      author: 'Morgan Housel',
      rentPrice: '${AppFormatters.rupeeSymbol}15/day',
      rating: '4.8',
      rentals: '1.8k rentals',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBMw8q5dL1Qg_ynm8F0aSlykIv2d5EqxR-_t75VlHgAwCvRtXkoBdLUev40AOjiVx_PNCgwUO9KuZr_MiLhQaOW0L1hEm_rO5Je4B3d19izwDQDEJNCbTEivGoyPme2KHXNceVB_CaDO7yBTQzcDhdXZ68e0FSfqW7T3l2SiKo7BnPpZRYLKWTMha8rO4xMXerhZ4ydXheIk5OFw9YlT8GixlTQ-MbJZEJuU9t1JKLWTDdltxgOVlVoSA',
      numericRentPrice: 15.0,
    ),
    ExploreBook(
      listingId: 203,
      title: 'Essentialism',
      author: 'Greg McKeown',
      rentPrice: '${AppFormatters.rupeeSymbol}10/day',
      rating: '4.7',
      rentals: '900 rentals',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCU9E5TlcvDDoZEnUoZhn4okSitskW2QSegkx1VP72Cs9KdCwo3V21HTyw-G_M4Ne6QOGcKHnd_bDuPfgocQ6zsghi3S7TGMxQ2FxFCcke0jWJJcYeqEr0CQRaQcpa4DD4xOSvdCrPIbDYdxR__SvExUHZi3_5qrJ0nmHdvILD6ZDlCtEYcibbx6ek5D-s8llnGnJApc_3qv2z6-UIzpo_DvMMlg6Bn06z7KK_NtOnC_giuNsyIqXO0UA',
      numericRentPrice: 10.0,
    ),
  ];

  static const List<CafeItem> allCafes = [
    CafeItem(
      name: 'The Coffee Cup',
      distance: '0.8 km',
      rating: '4.9',
      description:
          'A rustic wooden sanctuary with floor-to-ceiling bookshelves and premium artisan roasts.',
      books: '450+ Books Available',
      imageUrl: AppNetworkImages.cafeCoffeeCup,
      latitude: 12.9352,
      longitude: 77.6245,
    ),
    CafeItem(
      name: 'Lumina Reads',
      distance: '1.5 km',
      rating: '4.7',
      description:
          'Minimalist glass-fronted library caf\u00E9 offering a serene high-end experience.',
      books: '320+ Books Available',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDVGeygPIx7h65x0y2BpWZ2z43pqDy8DkOvAnS_3BJajY9vuh0uLeY_tpIP6JDoDDyRjei2zp_HpgTx4cB_yJHGK1B_gcFZLLew8mITHZ0OcDJnuR1z07iiFZhMzbLGnFXaobDc5qQxzFqQ_0zZuYqFBoIKRv1o3CvA5tb3XQVfuLhVsoCObfWz3QgTtqxnzFqTONmzDsZC2-oPL3CE5X0h7sMZLfZ8uwCm2n48znebz_iBJTWV6p19NA',
      latitude: 12.9784,
      longitude: 77.6408,
    ),
  ];

  static const List<AffordableBook> allAffordableBooks = [
    AffordableBook(
      listingId: 204,
      title: 'The Alchemist',
      author: 'Paulo Coelho',
      price: '${AppFormatters.rupeeSymbol}29/day',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuC3kCul_5W_oElV9BJTx-qtY1bMoZzPAcEGNw_9ko-yalbChXHaNarjKznc1erqc-_-SNmnvUFitz-fM6Mf35dVlWyny9Lu4ytMbClNK-zXfCOrRRlgDTUq-BVlnTGabx5N2pWoGE_pAVYeztj_dhVjgJTqMhNqpb3qC5UuJu-OdKdtAED6gYTKnS6ZnWldwf63902hU3FxcwTqntJjkyxlGzYvpnsnWE3czMdB8BMgc43zktY0jyvjOA',
      numericPrice: 29.0,
    ),
    AffordableBook(
      listingId: 205,
      title: '1984',
      author: 'George Orwell',
      price: '${AppFormatters.rupeeSymbol}19/day',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDHPHP-KXuhmin_LggsAsByYWLemgJb464PSqEdP1xVVLScVoRRS8hhFb6C8EpoqSiB6GCR1PSjRW1M2tvzf_6Fu9_K5Ip3UpJHzPunATeE3KmTL0tcue7VSaE2x8rsOBYuNwY36t5ICF7DtyfHqWjw_1uH8MfAuMS8h6D6GOOFGDo5GRQs0KbaUHk_nqgBYnUpSyrYjFfVvAEjuWtzLptbYDkMxEAiwHFD-u3ngU_D9M2yUbaNbEm9iA',
      numericPrice: 19.0,
    ),
    AffordableBook(
      listingId: 206,
      title: 'Pride and Prejudice',
      author: 'Jane Austen',
      price: '${AppFormatters.rupeeSymbol}35/day',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBeLYD_UFwjQ9edsv_9xtwjZnzyKSy6w56agiHccHN3ej2PpHbzi7EV1Esry-4DY73LYibckeYRHqQRoHINfbxLvyNx-XpWhSGNjoq1j_UMpPErTVBRPI3TrEMbfz2zUIQ5fvZIWBTa5xVPQWOd4IP8hqFhcbCBCrKUeWfRImhX8TK7vXrHmzv7SsPYpaRjrvNrO722ljJQZDd7QdiBNLMgI5jAxuFPRWGPw1ZM_PdF0eucdBYISjIiiw',
      numericPrice: 35.0,
    ),
    AffordableBook(
      listingId: 207,
      title: 'Start With Why',
      author: 'Simon Sinek',
      price: '${AppFormatters.rupeeSymbol}45/day',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCe-e2gZw3rcV0WB5M-nUpur2Diy4c3diWkcl4mBZoKjj_wRDz-lzhAZu1N98xsLCXizj0FI8FW0NIxNdqp3lsJp2OKSPOoq9uw6TE0bJ6ime-9bzzSA3YlygUpQp4iExhW-J4tRfbvozLI_whvAb_9X25ApxVZxH06bcQVSuo9IFbIe1EpsmKUGr3T_DfRyR0gONsOkt-rJe_Hgy6U4Xtj66jBZ9VERJ3nNOe_Ix64W2LN-60GAHGyFw',
      numericPrice: 45.0,
    ),
    AffordableBook(
      listingId: 208,
      title: 'The Great Gatsby',
      author: 'F. Scott Fitzgerald',
      price: '${AppFormatters.rupeeSymbol}39/day',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBEmMrDystDKX4KZbTydhGtDnnoedUkB0R9kTUpoGi5ZuU6LkWL3cR91t7xtFvldmjiMbag3TX4kiRkK54UNy05ba-3rmNOUam8lj2W5pggbw09BbYe5_63ks33tosQHGgPgfbTR_V1pzaK6ov5eip4AMM9zjADNXbFV3RD2j9ftKTt7ZrnJmvv1Dq8PBFpuprE_gPpll4CDx05nigZdA3Rqbpd3gIXuQcd3xjTEpkD1iAdEZH1LleAKg',
      numericPrice: 39.0,
    ),
  ];

  static const List<SearchBookItem> allSearchBooks = [
    SearchBookItem(
      id: 'psychology-money',
      listingId: 201,
      title: 'The Psychology of Money',
      author: 'Morgan Housel',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAtMfzhIn8CqwDuQ3Jye_ArRyrF3jtXPTY-Rpt0rfm_ZFyU6OVB6-CYkj3KU8XkLbB2xpPRlwYd33tNdLj62WZ8k7Cr88OekORc0cv_iytFgvLePHp5xKvAp9Sd2sBf-wtEkM7Q5dGAvPILBChuTkGDHdO0y_O3K2036XtgmmjYECI4D_sZfHWEzL9bmJhmQX9YMIUdzTAMVCJPTlulgrMYY0akE74_Voa_ep8gofeoW0XXJ3aVNDEYbA',
      rating: 4.8,
      reviewCount: '1.2k',
      rentPrice: 12,
      buyPrice: 299,
      locationName: 'Blue Tokai',
      distanceKm: 1.2,
    ),
    SearchBookItem(
      id: 'atomic-habits',
      listingId: 202,
      title: 'Atomic Habits',
      author: 'James Clear',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDBWFV6-sd75hGUDHE5HjgMa3_4FFNl60cmkpZAdfBDQXCZ1bdQoBGYoLQEZkyXMtx85SQSv31HXHIkJwcN0ewJawzh1JR-KwrLsRPOB-ZtLxVLRAssT70C1X-RUwAOIKZAsrqdOc9y3vKhtsTvArqsWW-tIYORKyMM88g3bN9_jWH0MPr-EhnZ5gSOp2Ic6_ifqZSoWTLJjyeRKO4Qg3L6bGtw8UZri7wgRNTmpSCXA1gd3CIfcg7s6A',
      rating: 4.9,
      reviewCount: '2.5k',
      rentPrice: 15,
      buyPrice: 349,
      locationName: 'Third Wave Coffee',
      distanceKm: 0.8,
      isFavorite: true,
    ),
  ];

  static final List<SearchBookItem> _dynamicSearchBooks =
      List.of(allSearchBooks);

  /// Resets dynamic in-memory modifications (such as favorites) back to defaults.
  static void resetDynamicBooks() {
    _dynamicSearchBooks.clear();
    _dynamicSearchBooks.addAll(allSearchBooks);
  }

  @override
  Future<ExploreFeedData> getExploreFeed({
    String? category,
    ExploreFilter? filter,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }

    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Failed to fetch explore feed from server.',
        500,
      );
    }

    if (returnEmpty || scenario == MockScenario.forceEmpty) {
      return ExploreFeedData(
        trendingBooks: const [],
        partnerCafes: const [],
        affordableBooks: const [],
        categories: defaultCategories,
        selectedCategory: category ?? 'All',
        searchBooks: const [],
        activeFilter: filter,
      );
    }

    if (scenario == MockScenario.randomSimulation) {
      final double randomVal = Random().nextDouble();
      if (randomVal < 0.25) {
        throw const NetworkFailure(
          'Simulated network timeout. Tap Try Again to reconnect.',
        );
      } else if (randomVal < 0.40) {
        return ExploreFeedData(
          trendingBooks: const [],
          partnerCafes: const [],
          affordableBooks: const [],
          categories: defaultCategories,
          selectedCategory: category ?? 'All',
          searchBooks: const [],
          activeFilter: filter,
        );
      }
    }

    final selected = category ?? 'All';

    // Simulate category-based filtering
    List<ExploreBook> trending = List.of(allTrendingBooks);
    List<AffordableBook> affordable = List.of(allAffordableBooks);

    if (selected == 'Fiction') {
      trending = trending
          .where((b) => b.title.contains('Essentialism') == false)
          .toList();
      affordable = affordable
          .where(
            (b) =>
                b.title == 'The Alchemist' ||
                b.title == '1984' ||
                b.title == 'Pride and Prejudice' ||
                b.title == 'The Great Gatsby',
          )
          .toList();
    } else if (selected == 'Self-Help') {
      trending = trending
          .where(
            (b) =>
                b.title == 'Atomic Habits' ||
                b.title == 'Essentialism',
          )
          .toList();
      affordable = affordable
          .where((b) => b.title == 'Start With Why')
          .toList();
    } else if (selected == 'Business') {
      trending = trending
          .where((b) => b.title == 'The Psychology of Money')
          .toList();
      affordable = affordable
          .where((b) => b.title == 'Start With Why')
          .toList();
    }

    return ExploreFeedData(
      trendingBooks: trending,
      partnerCafes: allCafes,
      affordableBooks: affordable,
      categories: defaultCategories,
      selectedCategory: selected,
      searchBooks: allSearchBooks,
      activeFilter: filter,
    );
  }

  @override
  Future<List<ExploreBook>> getTrendingBooks({String? category}) async {
    final feed = await getExploreFeed(category: category);
    return feed.trendingBooks;
  }

  @override
  Future<List<CafeItem>> getPartnerCafes() async {
    final feed = await getExploreFeed();
    return feed.partnerCafes;
  }

  @override
  Future<List<AffordableBook>> getAffordableBooks({String? category}) async {
    final feed = await getExploreFeed(category: category);
    return feed.affordableBooks;
  }

  @override
  Future<List<SearchBookItem>> getSearchBooks({
    String? query,
    ExploreFilter? filter,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const NetworkFailure(
        'Could not search books. Check connection.',
      );
    }
    if (returnEmpty || scenario == MockScenario.forceEmpty) return [];

    if (scenario == MockScenario.randomSimulation) {
      final double randomVal = Random().nextDouble();
      if (randomVal < 0.25) {
        throw const NetworkFailure(
          'Simulated network timeout. Tap Try Again to reconnect.',
        );
      } else if (randomVal < 0.40) {
        return [];
      }
    }

    Iterable<SearchBookItem> results = _dynamicSearchBooks;

    if (query != null && query.isNotEmpty) {
      final lowerQuery = query.toLowerCase();
      results = results.where(
        (b) =>
            b.title.toLowerCase().contains(lowerQuery) ||
            b.author.toLowerCase().contains(lowerQuery),
      );
    }

    if (filter != null) {
      results = results.where((b) {
        if (b.rentPrice < filter.minPrice) {
          return false;
        }
        if (b.rentPrice > filter.maxPrice) {
          return false;
        }
        if (b.distanceKm > filter.maxDistance) {
          return false;
        }
        return true;
      });
    }

    return results.toList();
  }

  @override
  Future<SearchBookItem> toggleSearchFavorite(String bookId) async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const NetworkFailure('Failed to update favorite status.');
    }
    final index = _dynamicSearchBooks.indexWhere((b) => b.id == bookId);
    if (index == -1) {
      throw const ServerFailure('Book not found in search catalog.');
    }
    final updated = _dynamicSearchBooks[index].copyWith(
      isFavorite: !_dynamicSearchBooks[index].isFavorite,
    );
    _dynamicSearchBooks[index] = updated;
    return updated;
  }
}
