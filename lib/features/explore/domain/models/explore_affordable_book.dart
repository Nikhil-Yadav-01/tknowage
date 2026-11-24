/// Pure Dart domain model representing an affordable book card in the Explore feed.
class AffordableBook {
  final int listingId;
  final String title;
  final String author;
  final String price;
  final String imageUrl;
  final double? numericPrice;

  const AffordableBook({
    required this.listingId,
    required this.title,
    required this.author,
    required this.price,
    required this.imageUrl,
    this.numericPrice,
  });

  AffordableBook copyWith({
    int? listingId,
    String? title,
    String? author,
    String? price,
    String? imageUrl,
    double? numericPrice,
  }) {
    return AffordableBook(
      listingId: listingId ?? this.listingId,
      title: title ?? this.title,
      author: author ?? this.author,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      numericPrice: numericPrice ?? this.numericPrice,
    );
  }

  Map<String, dynamic> toJson() => {
    'listingId': listingId,
    'title': title,
    'author': author,
    'price': price,
    'imageUrl': imageUrl,
    if (numericPrice != null) 'numericPrice': numericPrice,
  };

  factory AffordableBook.fromJson(Map<String, dynamic> json) => AffordableBook(
    listingId: json['listingId'] as int? ?? 0,
    title: json['title'] as String,
    author: json['author'] as String,
    price: json['price'] as String,
    imageUrl: json['imageUrl'] as String,
    numericPrice: (json['numericPrice'] as num?)?.toDouble(),
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AffordableBook &&
          runtimeType == other.runtimeType &&
          listingId == other.listingId &&
          title == other.title &&
          author == other.author &&
          price == other.price &&
          imageUrl == other.imageUrl &&
          numericPrice == other.numericPrice;

  @override
  int get hashCode => Object.hash(listingId, title, author, price, imageUrl, numericPrice);
}
