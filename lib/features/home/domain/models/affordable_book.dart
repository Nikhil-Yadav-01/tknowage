class AffordableBook {
  final int listingId;
  final String title;
  final String price;
  final String imageUrl;
  final String? author;
  final double? numericPrice;

  const AffordableBook({
    required this.listingId,
    required this.title,
    required this.price,
    required this.imageUrl,
    this.author,
    this.numericPrice,
  });

  AffordableBook copyWith({
    int? listingId,
    String? title,
    String? price,
    String? imageUrl,
    String? author,
    double? numericPrice,
  }) {
    return AffordableBook(
      listingId: listingId ?? this.listingId,
      title: title ?? this.title,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      author: author ?? this.author,
      numericPrice: numericPrice ?? this.numericPrice,
    );
  }

  Map<String, dynamic> toJson() => {
    'listingId': listingId,
    'title': title,
    'price': price,
    'imageUrl': imageUrl,
    'author': author,
    if (numericPrice != null) 'numericPrice': numericPrice,
  };

  factory AffordableBook.fromJson(Map<String, dynamic> json) => AffordableBook(
    listingId: json['listingId'] as int? ?? 0,
    title: json['title'] as String,
    price: json['price'] as String,
    imageUrl: json['imageUrl'] as String,
    author: json['author'] as String?,
    numericPrice: (json['numericPrice'] as num?)?.toDouble(),
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AffordableBook &&
          runtimeType == other.runtimeType &&
          listingId == other.listingId &&
          title == other.title &&
          price == other.price &&
          imageUrl == other.imageUrl &&
          author == other.author &&
          numericPrice == other.numericPrice;

  @override
  int get hashCode => Object.hash(listingId, title, price, imageUrl, author, numericPrice);
}
