import 'explore_affordable_book.dart';
import 'explore_book.dart';
import 'explore_cafe_item.dart';
import 'explore_filter.dart';
import 'search_book_item.dart';

/// Aggregated domain model representing the complete Explore feed state.
///
/// Has ZERO Flutter or Riverpod dependencies.
class ExploreFeedData {
  final List<ExploreBook> trendingBooks;
  final List<CafeItem> partnerCafes;
  final List<AffordableBook> affordableBooks;
  final List<String> categories;
  final String selectedCategory;
  final List<SearchBookItem> searchBooks;
  final ExploreFilter? activeFilter;

  const ExploreFeedData({
    required this.trendingBooks,
    required this.partnerCafes,
    required this.affordableBooks,
    required this.categories,
    required this.selectedCategory,
    required this.searchBooks,
    this.activeFilter,
  });

  bool get isEmpty =>
      trendingBooks.isEmpty &&
      partnerCafes.isEmpty &&
      affordableBooks.isEmpty;

  ExploreFeedData copyWith({
    List<ExploreBook>? trendingBooks,
    List<CafeItem>? partnerCafes,
    List<AffordableBook>? affordableBooks,
    List<String>? categories,
    String? selectedCategory,
    List<SearchBookItem>? searchBooks,
    ExploreFilter? activeFilter,
  }) {
    return ExploreFeedData(
      trendingBooks: trendingBooks ?? this.trendingBooks,
      partnerCafes: partnerCafes ?? this.partnerCafes,
      affordableBooks: affordableBooks ?? this.affordableBooks,
      categories: categories ?? this.categories,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchBooks: searchBooks ?? this.searchBooks,
      activeFilter: activeFilter ?? this.activeFilter,
    );
  }

  Map<String, dynamic> toJson() => {
    'trendingBooks': trendingBooks.map((e) => e.toJson()).toList(),
    'partnerCafes': partnerCafes.map((e) => e.toJson()).toList(),
    'affordableBooks': affordableBooks.map((e) => e.toJson()).toList(),
    'categories': categories,
    'selectedCategory': selectedCategory,
    'searchBooks': searchBooks.map((e) => e.toJson()).toList(),
    'activeFilter': activeFilter?.toJson(),
  };

  factory ExploreFeedData.fromJson(Map<String, dynamic> json) =>
      ExploreFeedData(
        trendingBooks: (json['trendingBooks'] as List<dynamic>? ?? [])
            .map((e) => ExploreBook.fromJson(e as Map<String, dynamic>))
            .toList(),
        partnerCafes: (json['partnerCafes'] as List<dynamic>? ?? [])
            .map((e) => CafeItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        affordableBooks: (json['affordableBooks'] as List<dynamic>? ?? [])
            .map((e) => AffordableBook.fromJson(e as Map<String, dynamic>))
            .toList(),
        categories: (json['categories'] as List<dynamic>? ?? [])
            .cast<String>(),
        selectedCategory: json['selectedCategory'] as String? ?? 'All',
        searchBooks: (json['searchBooks'] as List<dynamic>? ?? [])
            .map((e) => SearchBookItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        activeFilter: json['activeFilter'] != null
            ? ExploreFilter.fromJson(
                json['activeFilter'] as Map<String, dynamic>,
              )
            : null,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExploreFeedData &&
          runtimeType == other.runtimeType &&
          selectedCategory == other.selectedCategory &&
          activeFilter == other.activeFilter &&
          _listEquals(trendingBooks, other.trendingBooks) &&
          _listEquals(partnerCafes, other.partnerCafes) &&
          _listEquals(affordableBooks, other.affordableBooks) &&
          _listEquals(categories, other.categories) &&
          _listEquals(searchBooks, other.searchBooks);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(trendingBooks),
    Object.hashAll(partnerCafes),
    Object.hashAll(affordableBooks),
    Object.hashAll(categories),
    selectedCategory,
    Object.hashAll(searchBooks),
    activeFilter,
  );

  static bool _listEquals<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
