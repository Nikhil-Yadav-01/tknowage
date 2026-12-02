/// Pure Dart domain model representing a trending book in the Explore feed.
class ExploreBook {
  final int listingId;
  final String title;
  final String author;
  final String rentPrice;
  final String rating;
  final String rentals;
  final String imageUrl;
  final double? numericRentPrice;
  final double? numericBuyPrice;
  final String? listingTypeName;
  final String? condition;

  const ExploreBook({
    required this.listingId,
    required this.title,
    required this.author,
    required this.rentPrice,
    required this.rating,
    required this.rentals,
    required this.imageUrl,
    this.numericRentPrice,
    this.numericBuyPrice,
    this.listingTypeName,
    this.condition,
  });

  bool get isRentable => (numericRentPrice ?? 0) > 0;
  bool get isPurchasable => (numericBuyPrice ?? 0) > 0;

  ExploreBook copyWith({
    int? listingId,
    String? title,
    String? author,
    String? rentPrice,
    String? rating,
    String? rentals,
    String? imageUrl,
    double? numericRentPrice,
    double? numericBuyPrice,
    String? listingTypeName,
    String? condition,
  }) {
    return ExploreBook(
      listingId: listingId ?? this.listingId,
      title: title ?? this.title,
      author: author ?? this.author,
      rentPrice: rentPrice ?? this.rentPrice,
      rating: rating ?? this.rating,
      rentals: rentals ?? this.rentals,
      imageUrl: imageUrl ?? this.imageUrl,
      numericRentPrice: numericRentPrice ?? this.numericRentPrice,
      numericBuyPrice: numericBuyPrice ?? this.numericBuyPrice,
      listingTypeName: listingTypeName ?? this.listingTypeName,
      condition: condition ?? this.condition,
    );
  }

  Map<String, dynamic> toJson() => {
    'listingId': listingId,
    'title': title,
    'author': author,
    'rentPrice': rentPrice,
    'rating': rating,
    'rentals': rentals,
    'imageUrl': imageUrl,
    if (numericRentPrice != null) 'numericRentPrice': numericRentPrice,
    if (numericBuyPrice != null) 'numericBuyPrice': numericBuyPrice,
    if (listingTypeName != null) 'listingTypeName': listingTypeName,
    if (condition != null) 'condition': condition,
  };

  factory ExploreBook.fromJson(Map<String, dynamic> json) => ExploreBook(
    listingId: json['listingId'] as int? ?? 0,
    title: json['title'] as String,
    author: json['author'] as String,
    rentPrice: json['rentPrice'] as String,
    rating: json['rating'] as String,
    rentals: json['rentals'] as String,
    imageUrl: json['imageUrl'] as String,
    numericRentPrice: (json['numericRentPrice'] as num?)?.toDouble(),
    numericBuyPrice: (json['numericBuyPrice'] as num?)?.toDouble(),
    listingTypeName: json['listingTypeName'] as String?,
    condition: json['condition'] as String?,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExploreBook &&
          runtimeType == other.runtimeType &&
          listingId == other.listingId &&
          title == other.title &&
          author == other.author &&
          rentPrice == other.rentPrice &&
          rating == other.rating &&
          rentals == other.rentals &&
          imageUrl == other.imageUrl &&
          numericRentPrice == other.numericRentPrice &&
          numericBuyPrice == other.numericBuyPrice &&
          listingTypeName == other.listingTypeName &&
          condition == other.condition;

  @override
  int get hashCode => Object.hash(
    listingId,
    title,
    author,
    rentPrice,
    rating,
    rentals,
    imageUrl,
    numericRentPrice,
    numericBuyPrice,
    listingTypeName,
    condition,
  );
}
