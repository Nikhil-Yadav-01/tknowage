/// Pure Dart domain model representing a book in search results and explore discovery.
class SearchBookItem {
  final String id;
  final int listingId;
  final String title;
  final String author;
  final String imageUrl;
  final double rating;
  final String reviewCount;
  final double rentPrice;
  final double buyPrice;
  final String locationName;
  final double distanceKm;
  final bool hasKnownDistance;
  final bool isAvailable;
  final bool isFavorite;
  final String? listingTypeName;
  final String? condition;

  const SearchBookItem({
    required this.id,
    required this.listingId,
    required this.title,
    required this.author,
    required this.imageUrl,
    required this.rating,
    required this.reviewCount,
    required this.rentPrice,
    required this.buyPrice,
    required this.locationName,
    required this.distanceKm,
    this.hasKnownDistance = true,
    this.isAvailable = true,
    this.isFavorite = false,
    this.listingTypeName,
    this.condition,
  });

  bool get isRentable => rentPrice > 0;
  bool get isPurchasable => buyPrice > 0;

  SearchBookItem copyWith({
    String? id,
    int? listingId,
    String? title,
    String? author,
    String? imageUrl,
    double? rating,
    String? reviewCount,
    double? rentPrice,
    double? buyPrice,
    String? locationName,
    double? distanceKm,
    bool? hasKnownDistance,
    bool? isAvailable,
    bool? isFavorite,
    String? listingTypeName,
    String? condition,
  }) {
    return SearchBookItem(
      id: id ?? this.id,
      listingId: listingId ?? this.listingId,
      title: title ?? this.title,
      author: author ?? this.author,
      imageUrl: imageUrl ?? this.imageUrl,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      rentPrice: rentPrice ?? this.rentPrice,
      buyPrice: buyPrice ?? this.buyPrice,
      locationName: locationName ?? this.locationName,
      distanceKm: distanceKm ?? this.distanceKm,
      hasKnownDistance: hasKnownDistance ?? this.hasKnownDistance,
      isAvailable: isAvailable ?? this.isAvailable,
      isFavorite: isFavorite ?? this.isFavorite,
      listingTypeName: listingTypeName ?? this.listingTypeName,
      condition: condition ?? this.condition,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'listingId': listingId,
    'title': title,
    'author': author,
    'imageUrl': imageUrl,
    'rating': rating,
    'reviewCount': reviewCount,
    'rentPrice': rentPrice,
    'buyPrice': buyPrice,
    'locationName': locationName,
    'distanceKm': distanceKm,
    'hasKnownDistance': hasKnownDistance,
    'isAvailable': isAvailable,
    'isFavorite': isFavorite,
    if (listingTypeName != null) 'listingTypeName': listingTypeName,
    if (condition != null) 'condition': condition,
  };

  factory SearchBookItem.fromJson(Map<String, dynamic> json) => SearchBookItem(
    id: json['id'] as String,
    listingId: json['listingId'] as int? ?? 0,
    title: json['title'] as String,
    author: json['author'] as String,
    imageUrl: json['imageUrl'] as String,
    rating: (json['rating'] as num).toDouble(),
    reviewCount: json['reviewCount'] as String,
    rentPrice: (json['rentPrice'] as num).toDouble(),
    buyPrice: (json['buyPrice'] as num).toDouble(),
    locationName: json['locationName'] as String,
    distanceKm: (json['distanceKm'] as num).toDouble(),
    hasKnownDistance: json['hasKnownDistance'] as bool? ?? true,
    isAvailable: json['isAvailable'] as bool? ?? true,
    isFavorite: json['isFavorite'] as bool? ?? false,
    listingTypeName: json['listingTypeName'] as String?,
    condition: json['condition'] as String?,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SearchBookItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          listingId == other.listingId &&
          title == other.title &&
          author == other.author &&
          imageUrl == other.imageUrl &&
          rating == other.rating &&
          reviewCount == other.reviewCount &&
          rentPrice == other.rentPrice &&
          buyPrice == other.buyPrice &&
          locationName == other.locationName &&
          distanceKm == other.distanceKm &&
          hasKnownDistance == other.hasKnownDistance &&
          isAvailable == other.isAvailable &&
          isFavorite == other.isFavorite &&
          listingTypeName == other.listingTypeName &&
          condition == other.condition;

  @override
  int get hashCode => Object.hash(
    id,
    listingId,
    title,
    author,
    imageUrl,
    rating,
    reviewCount,
    rentPrice,
    buyPrice,
    locationName,
    distanceKm,
    hasKnownDistance,
    isAvailable,
    isFavorite,
    listingTypeName,
    condition,
  );
}
