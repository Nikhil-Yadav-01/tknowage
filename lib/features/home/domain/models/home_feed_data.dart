import 'affordable_book.dart';
import 'book_item.dart';
import 'cafe_item.dart';
import 'community_book.dart';
import 'dashboard_item.dart';

/// Aggregated domain model representing the complete Home feed state.
///
/// Completely decoupled from UI, Flutter, and Riverpod.
class HomeFeedData {
  final List<DashboardItem> dashboardItems;
  final List<BookItem> trendingBooks;
  final List<CafeItem> partnerCafes;
  final List<AffordableBook> affordableBooks;
  final List<CommunityBook> communityBooks;
  final Set<int> favoriteTrendingIndices;
  final BookItem? continueReadingBook;
  final String? activeLocationLabel;
  final String? membershipTierLabel;
  final String? heroBannerSubtitle;
  final double? continueReadingProgress;

  const HomeFeedData({
    required this.dashboardItems,
    required this.trendingBooks,
    required this.partnerCafes,
    required this.affordableBooks,
    required this.communityBooks,
    required this.favoriteTrendingIndices,
    this.continueReadingBook,
    this.activeLocationLabel,
    this.membershipTierLabel,
    this.heroBannerSubtitle,
    this.continueReadingProgress,
  });

  HomeFeedData copyWith({
    List<DashboardItem>? dashboardItems,
    List<BookItem>? trendingBooks,
    List<CafeItem>? partnerCafes,
    List<AffordableBook>? affordableBooks,
    List<CommunityBook>? communityBooks,
    Set<int>? favoriteTrendingIndices,
    BookItem? continueReadingBook,
    bool clearContinueReading = false,
    String? activeLocationLabel,
    String? membershipTierLabel,
    String? heroBannerSubtitle,
    double? continueReadingProgress,
  }) {
    return HomeFeedData(
      dashboardItems: dashboardItems ?? this.dashboardItems,
      trendingBooks: trendingBooks ?? this.trendingBooks,
      partnerCafes: partnerCafes ?? this.partnerCafes,
      affordableBooks: affordableBooks ?? this.affordableBooks,
      communityBooks: communityBooks ?? this.communityBooks,
      favoriteTrendingIndices:
          favoriteTrendingIndices ?? this.favoriteTrendingIndices,
      continueReadingBook: clearContinueReading
          ? null
          : continueReadingBook ?? this.continueReadingBook,
      activeLocationLabel: activeLocationLabel ?? this.activeLocationLabel,
      membershipTierLabel: membershipTierLabel ?? this.membershipTierLabel,
      heroBannerSubtitle: heroBannerSubtitle ?? this.heroBannerSubtitle,
      continueReadingProgress:
          continueReadingProgress ?? this.continueReadingProgress,
    );
  }

  Map<String, dynamic> toJson() => {
    'dashboardItems': dashboardItems.map((e) => e.toJson()).toList(),
    'trendingBooks': trendingBooks.map((e) => e.toJson()).toList(),
    'partnerCafes': partnerCafes.map((e) => e.toJson()).toList(),
    'affordableBooks': affordableBooks.map((e) => e.toJson()).toList(),
    'communityBooks': communityBooks.map((e) => e.toJson()).toList(),
    'favoriteTrendingIndices': favoriteTrendingIndices.toList(),
    if (continueReadingBook != null)
      'continueReadingBook': continueReadingBook!.toJson(),
    if (activeLocationLabel != null)
      'activeLocationLabel': activeLocationLabel,
    if (membershipTierLabel != null)
      'membershipTierLabel': membershipTierLabel,
    if (heroBannerSubtitle != null) 'heroBannerSubtitle': heroBannerSubtitle,
    if (continueReadingProgress != null)
      'continueReadingProgress': continueReadingProgress,
  };

  factory HomeFeedData.fromJson(Map<String, dynamic> json) {
    return HomeFeedData(
      dashboardItems: (json['dashboardItems'] as List<dynamic>?)
              ?.map((e) => DashboardItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      trendingBooks: (json['trendingBooks'] as List<dynamic>?)
              ?.map((e) => BookItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      partnerCafes: (json['partnerCafes'] as List<dynamic>?)
              ?.map((e) => CafeItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      affordableBooks: (json['affordableBooks'] as List<dynamic>?)
              ?.map((e) => AffordableBook.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      communityBooks: (json['communityBooks'] as List<dynamic>?)
              ?.map((e) => CommunityBook.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      favoriteTrendingIndices: (json['favoriteTrendingIndices'] as List<dynamic>?)
              ?.map((e) => e as int)
              .toSet() ??
          const {},
      continueReadingBook: json['continueReadingBook'] != null
          ? BookItem.fromJson(json['continueReadingBook'] as Map<String, dynamic>)
          : null,
      activeLocationLabel: json['activeLocationLabel'] as String?,
      membershipTierLabel: json['membershipTierLabel'] as String?,
      heroBannerSubtitle: json['heroBannerSubtitle'] as String?,
      continueReadingProgress:
          (json['continueReadingProgress'] as num?)?.toDouble(),
    );
  }
}
