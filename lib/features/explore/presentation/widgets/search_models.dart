class SearchBookItem {
  final String id;
  final String title;
  final String author;
  final String imageUrl;
  final double rating;
  final String reviewCount;
  final double rentPrice;
  final double buyPrice;
  final String locationName;
  final double distanceKm;
  final bool isAvailable;
  final bool isFavorite;

  const SearchBookItem({
    required this.id,
    required this.title,
    required this.author,
    required this.imageUrl,
    required this.rating,
    required this.reviewCount,
    required this.rentPrice,
    required this.buyPrice,
    required this.locationName,
    required this.distanceKm,
    this.isAvailable = true,
    this.isFavorite = false,
  });

  SearchBookItem copyWith({
    String? id,
    String? title,
    String? author,
    String? imageUrl,
    double? rating,
    String? reviewCount,
    double? rentPrice,
    double? buyPrice,
    String? locationName,
    double? distanceKm,
    bool? isAvailable,
    bool? isFavorite,
  }) {
    return SearchBookItem(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      imageUrl: imageUrl ?? this.imageUrl,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      rentPrice: rentPrice ?? this.rentPrice,
      buyPrice: buyPrice ?? this.buyPrice,
      locationName: locationName ?? this.locationName,
      distanceKm: distanceKm ?? this.distanceKm,
      isAvailable: isAvailable ?? this.isAvailable,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}

class SearchFilterChipData {
  final String id;
  final String label;

  const SearchFilterChipData({required this.id, required this.label});
}
