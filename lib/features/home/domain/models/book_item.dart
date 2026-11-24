class BookItem {
  final int listingId;
  final String title;
  final String author;
  final String imageUrl;
  final double? buyPrice;
  final double? rentPrice;

  const BookItem({
    required this.listingId,
    required this.title,
    required this.author,
    required this.imageUrl,
    this.buyPrice,
    this.rentPrice,
  });

  BookItem copyWith({
    int? listingId,
    String? title,
    String? author,
    String? imageUrl,
    double? buyPrice,
    double? rentPrice,
  }) {
    return BookItem(
      listingId: listingId ?? this.listingId,
      title: title ?? this.title,
      author: author ?? this.author,
      imageUrl: imageUrl ?? this.imageUrl,
      buyPrice: buyPrice ?? this.buyPrice,
      rentPrice: rentPrice ?? this.rentPrice,
    );
  }

  Map<String, dynamic> toJson() => {
    'listingId': listingId,
    'title': title,
    'author': author,
    'imageUrl': imageUrl,
    if (buyPrice != null) 'buyPrice': buyPrice,
    if (rentPrice != null) 'rentPrice': rentPrice,
  };

  factory BookItem.fromJson(Map<String, dynamic> json) => BookItem(
    listingId: json['listingId'] as int? ?? 0,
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
          title == other.title &&
          author == other.author &&
          imageUrl == other.imageUrl &&
          buyPrice == other.buyPrice &&
          rentPrice == other.rentPrice;

  @override
  int get hashCode => Object.hash(listingId, title, author, imageUrl, buyPrice, rentPrice);
}
