import '../models/explore_affordable_book.dart';
import '../models/explore_book.dart';
import '../models/explore_cafe_item.dart';
import '../models/explore_feed_data.dart';
import '../models/explore_filter.dart';
import '../models/search_book_item.dart';

/// Abstract contract for the Explore repository.
///
/// Implemented by fake/mock data sources during development/testing
/// and by API data sources in production.
abstract class ExploreRepository {
  /// Fetches the aggregated feed for Explore screen, optionally filtered
  /// by category and active filter criteria.
  Future<ExploreFeedData> getExploreFeed({
    String? category,
    ExploreFilter? filter,
  });

  /// Fetches trending books for the carousel, optionally filtered by category.
  Future<List<ExploreBook>> getTrendingBooks({String? category});

  /// Fetches partner cafes.
  Future<List<CafeItem>> getPartnerCafes();

  /// Fetches affordable books, optionally filtered by category.
  Future<List<AffordableBook>> getAffordableBooks({String? category});

  /// Fetches search suggestions and search book items.
  Future<List<SearchBookItem>> getSearchBooks({
    String? query,
    ExploreFilter? filter,
  });

  /// Toggles favorite status for a search book item.
  Future<SearchBookItem> toggleSearchFavorite(String bookId);
}
