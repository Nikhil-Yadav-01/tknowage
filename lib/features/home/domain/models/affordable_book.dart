class AffordableBook {
  final String title;
  final String price;
  final String imageUrl;
  final String? author;

  const AffordableBook({
    required this.title,
    required this.price,
    required this.imageUrl,
    this.author,
  });

  AffordableBook copyWith({
    String? title,
    String? price,
    String? imageUrl,
    String? author
  }) {
    return AffordableBook(
      title: title ?? this.title,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      author: author ?? this.author,
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'price': price,
    'imageUrl': imageUrl,
    'author': author
  };

  factory AffordableBook.fromJson(Map<String, dynamic> json) => AffordableBook(
    title: json['title'] as String,
    price: json['price'] as String,
    imageUrl: json['imageUrl'] as String,
    author: json['author'] as String?,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AffordableBook &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          price == other.price &&
          imageUrl == other.imageUrl &&
          author == other.author  ;

  @override
  int get hashCode => Object.hash(title, price, imageUrl, author);
}
