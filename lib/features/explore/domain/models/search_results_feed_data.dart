import 'search_book_item.dart';
import 'search_filter_chip_data.dart';

/// Pure Dart domain model representing the complete aggregated state of the Search Results feed.
class SearchResultsFeedData {
  final String query;
  final List<SearchBookItem> books;
  final List<SearchFilterChipData> activeFilters;

  const SearchResultsFeedData({
    required this.query,
    required this.books,
    this.activeFilters = const [],
  });

  SearchResultsFeedData copyWith({
    String? query,
    List<SearchBookItem>? books,
    List<SearchFilterChipData>? activeFilters,
  }) {
    return SearchResultsFeedData(
      query: query ?? this.query,
      books: books ?? this.books,
      activeFilters: activeFilters ?? this.activeFilters,
    );
  }

  Map<String, dynamic> toJson() => {
    'query': query,
    'books': books.map((b) => b.toJson()).toList(),
    'activeFilters': activeFilters.map((f) => f.toJson()).toList(),
  };

  factory SearchResultsFeedData.fromJson(Map<String, dynamic> json) =>
      SearchResultsFeedData(
        query: json['query'] as String? ?? '',
        books: (json['books'] as List<dynamic>?)
                ?.map((e) => SearchBookItem.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
        activeFilters: (json['activeFilters'] as List<dynamic>?)
                ?.map((e) =>
                    SearchFilterChipData.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SearchResultsFeedData &&
          runtimeType == other.runtimeType &&
          query == other.query &&
          _listEquals(books, other.books) &&
          _listEquals(activeFilters, other.activeFilters);

  @override
  int get hashCode => Object.hash(
        query,
        Object.hashAll(books),
        Object.hashAll(activeFilters),
      );

  static bool _listEquals<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
