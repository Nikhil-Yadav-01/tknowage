/// Pure Dart domain model representing a book in the user's wishlist.
class WishlistBook {
  final int? listingId;
  final int? bookId;
  final String title;
  final String author;
  final String rentPrice;
  final String imageUrl;
  final double? buyPrice;
  final double? numericRentPrice;
  final int? listingTypeId;

  const WishlistBook({
    this.listingId,
    this.bookId,
    required this.title,
    required this.author,
    required this.rentPrice,
    required this.imageUrl,
    this.buyPrice,
    this.numericRentPrice,
    this.listingTypeId,
  });

  WishlistBook copyWith({
    int? listingId,
    int? bookId,
    String? title,
    String? author,
    String? rentPrice,
    String? imageUrl,
    double? buyPrice,
    double? numericRentPrice,
    int? listingTypeId,
  }) {
    return WishlistBook(
      listingId: listingId ?? this.listingId,
      bookId: bookId ?? this.bookId,
      title: title ?? this.title,
      author: author ?? this.author,
      rentPrice: rentPrice ?? this.rentPrice,
      imageUrl: imageUrl ?? this.imageUrl,
      buyPrice: buyPrice ?? this.buyPrice,
      numericRentPrice: numericRentPrice ?? this.numericRentPrice,
      listingTypeId: listingTypeId ?? this.listingTypeId,
    );
  }

  Map<String, dynamic> toJson() => {
    if (listingId != null) 'listingId': listingId,
    if (bookId != null) 'bookId': bookId,
    'title': title,
    'author': author,
    'rentPrice': rentPrice,
    'imageUrl': imageUrl,
    if (buyPrice != null) 'buyPrice': buyPrice,
    if (numericRentPrice != null) 'numericRentPrice': numericRentPrice,
    if (listingTypeId != null) 'listingTypeId': listingTypeId,
  };

  factory WishlistBook.fromJson(Map<String, dynamic> json) => WishlistBook(
    listingId: json['listingId'] as int?,
    bookId: json['bookId'] as int?,
    title: json['title'] as String,
    author: json['author'] as String,
    rentPrice: json['rentPrice'] as String,
    imageUrl: json['imageUrl'] as String,
    buyPrice: (json['buyPrice'] as num?)?.toDouble(),
    numericRentPrice: (json['numericRentPrice'] as num?)?.toDouble(),
    listingTypeId: json['listingTypeId'] as int?,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WishlistBook &&
          runtimeType == other.runtimeType &&
          listingId == other.listingId &&
          bookId == other.bookId &&
          title == other.title &&
          author == other.author &&
          rentPrice == other.rentPrice &&
          imageUrl == other.imageUrl &&
          buyPrice == other.buyPrice &&
          numericRentPrice == other.numericRentPrice &&
          listingTypeId == other.listingTypeId;

  @override
  int get hashCode => Object.hash(
    listingId,
    bookId,
    title,
    author,
    rentPrice,
    imageUrl,
    buyPrice,
    numericRentPrice,
    listingTypeId,
  );
}
