/// Pure Dart domain model representing an affordable book card in the Explore feed.
class AffordableBook {
  final String title;
  final String author;
  final String price;
  final String imageUrl;

  const AffordableBook({
    required this.title,
    required this.author,
    required this.price,
    required this.imageUrl,
  });

  AffordableBook copyWith({
    String? title,
    String? author,
    String? price,
    String? imageUrl,
  }) {
    return AffordableBook(
      title: title ?? this.title,
      author: author ?? this.author,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'author': author,
    'price': price,
    'imageUrl': imageUrl,
  };

  factory AffordableBook.fromJson(Map<String, dynamic> json) => AffordableBook(
    title: json['title'] as String,
    author: json['author'] as String,
    price: json['price'] as String,
    imageUrl: json['imageUrl'] as String,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AffordableBook &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          author == other.author &&
          price == other.price &&
          imageUrl == other.imageUrl;

  @override
  int get hashCode => Object.hash(title, author, price, imageUrl);
}
