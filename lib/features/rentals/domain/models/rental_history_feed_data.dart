import 'rental_history_item.dart';

/// Pure Dart domain model representing the complete aggregated state of the Rental History feed.
class RentalHistoryFeedData {
  final List<RentalHistoryItem> rentals;
  final String selectedFilter;
  final String searchQuery;
  final List<String> filters;

  const RentalHistoryFeedData({
    required this.rentals,
    this.selectedFilter = 'All',
    this.searchQuery = '',
    this.filters = const ['All', 'Active', 'Completed', 'Late'],
  });

  /// Evaluates and returns filtered rentals matching the active status filter and search query.
  List<RentalHistoryItem> get filteredRentals {
    final query = searchQuery.trim().toLowerCase();

    return rentals.where((rental) {
      final matchesSearch = query.isEmpty ||
          rental.title.toLowerCase().contains(query) ||
          rental.author.toLowerCase().contains(query);

      final matchesFilter =
          selectedFilter == 'All' || rental.status == selectedFilter;

      return matchesSearch && matchesFilter;
    }).toList();
  }

  bool get isEmpty => rentals.isEmpty;

  RentalHistoryFeedData copyWith({
    List<RentalHistoryItem>? rentals,
    String? selectedFilter,
    String? searchQuery,
    List<String>? filters,
  }) {
    return RentalHistoryFeedData(
      rentals: rentals ?? this.rentals,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      filters: filters ?? this.filters,
    );
  }

  Map<String, dynamic> toJson() => {
        'rentals': rentals.map((r) => r.toJson()).toList(),
        'selectedFilter': selectedFilter,
        'searchQuery': searchQuery,
        'filters': filters,
      };

  factory RentalHistoryFeedData.fromJson(Map<String, dynamic> json) =>
      RentalHistoryFeedData(
        rentals: (json['rentals'] as List<dynamic>?)
                ?.map((e) =>
                    RentalHistoryItem.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
        selectedFilter: json['selectedFilter'] as String? ?? 'All',
        searchQuery: json['searchQuery'] as String? ?? '',
        filters: (json['filters'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            const ['All', 'Active', 'Completed', 'Late'],
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RentalHistoryFeedData &&
          runtimeType == other.runtimeType &&
          selectedFilter == other.selectedFilter &&
          searchQuery == other.searchQuery &&
          _listEquals(rentals, other.rentals) &&
          _listEquals(filters, other.filters);

  @override
  int get hashCode => Object.hash(
        selectedFilter,
        searchQuery,
        Object.hashAll(rentals),
        Object.hashAll(filters),
      );

  static bool _listEquals<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
