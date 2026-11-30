class BookItem {
  final int listingId;
  final int? bookId;
  final String title;
  final String author;
  final String imageUrl;
  final double? buyPrice;
  final double? rentPrice;

  const BookItem({
    required this.listingId,
    this.bookId,
    required this.title,
    required this.author,
    required this.imageUrl,
    this.buyPrice,
    this.rentPrice,
  });

  BookItem copyWith({
    int? listingId,
    int? bookId,
    String? title,
    String? author,
    String? imageUrl,
    double? buyPrice,
    double? rentPrice,
  }) {
    return BookItem(
      listingId: listingId ?? this.listingId,
      bookId: bookId ?? this.bookId,
      title: title ?? this.title,
      author: author ?? this.author,
      imageUrl: imageUrl ?? this.imageUrl,
      buyPrice: buyPrice ?? this.buyPrice,
      rentPrice: rentPrice ?? this.rentPrice,
    );
  }

  Map<String, dynamic> toJson() => {
    'listingId': listingId,
    if (bookId != null) 'bookId': bookId,
    'title': title,
    'author': author,
    'imageUrl': imageUrl,
    if (buyPrice != null) 'buyPrice': buyPrice,
    if (rentPrice != null) 'rentPrice': rentPrice,
  };

  factory BookItem.fromJson(Map<String, dynamic> json) => BookItem(
    listingId: json['listingId'] as int? ?? 0,
    bookId: json['bookId'] as int?,
    title: json['title'] as String,
    author: json['author'] as String,
    imageUrl: json['imageUrl'] as String,
    buyPrice: (json['buyPrice'] as num?)?.toDouble(),
    rentPrice: (json['rentPrice'] as num?)?.toDouble(),
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookItem &&
          runtimeType == other.runtimeType &&
          listingId == other.listingId &&
          bookId == other.bookId &&
          title == other.title &&
          author == other.author &&
          imageUrl == other.imageUrl &&
          buyPrice == other.buyPrice &&
          rentPrice == other.rentPrice;

  @override
  int get hashCode =>
      Object.hash(listingId, bookId, title, author, imageUrl, buyPrice, rentPrice);
}
