import '../models/home_feed_data.dart';

/// Abstract contract for fetching and mutating Home feed data.
///
/// Follows pure Dart domain boundaries without Flutter/Riverpod dependencies.
abstract class HomeRepository {
  /// Fetches the complete aggregated home feed data.
  Future<HomeFeedData> getHomeFeed();

  /// Toggles favorite status for a trending book by index.
  Future<void> toggleFavoriteTrending(int index);
}
