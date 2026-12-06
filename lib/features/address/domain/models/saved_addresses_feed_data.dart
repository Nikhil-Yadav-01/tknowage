import 'saved_address.dart';

/// Aggregated feed state for the Saved Addresses screen.
class SavedAddressesFeedData {
  final List<SavedAddress> addresses;
  final String searchQuery;
  final String mapImageUrl;

  const SavedAddressesFeedData({
    this.addresses = const [],
    this.searchQuery = '',
    this.mapImageUrl = '',
  });

  /// Addresses filtered by [searchQuery].
  List<SavedAddress> get filteredAddresses {
    if (searchQuery.trim().isEmpty) return addresses;
    final query = searchQuery.toLowerCase().trim();
    return addresses.where((item) {
      return item.title.toLowerCase().contains(query) ||
          item.address.toLowerCase().contains(query) ||
          (item.addressLine1?.toLowerCase().contains(query) ?? false) ||
          (item.addressLine2?.toLowerCase().contains(query) ?? false) ||
          (item.city?.toLowerCase().contains(query) ?? false) ||
          (item.state?.toLowerCase().contains(query) ?? false) ||
          (item.postalCode?.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  bool get isEmpty => addresses.isEmpty;

  SavedAddressesFeedData copyWith({
    List<SavedAddress>? addresses,
    String? searchQuery,
    String? mapImageUrl,
  }) {
    return SavedAddressesFeedData(
      addresses: addresses ?? this.addresses,
      searchQuery: searchQuery ?? this.searchQuery,
      mapImageUrl: mapImageUrl ?? this.mapImageUrl,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SavedAddressesFeedData &&
          runtimeType == other.runtimeType &&
          searchQuery == other.searchQuery &&
          mapImageUrl == other.mapImageUrl &&
          _listEquals(addresses, other.addresses);

  @override
  int get hashCode => Object.hash(
        Object.hashAll(addresses),
        searchQuery,
        mapImageUrl,
      );

  static bool _listEquals(List<SavedAddress> a, List<SavedAddress> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
