/// Pure Dart domain model representing a book in the user's wishlist.
class WishlistBook {
  final String title;
  final String author;
  final String rentPrice;
  final String imageUrl;

  const WishlistBook({
    required this.title,
    required this.author,
    required this.rentPrice,
    required this.imageUrl,
  });

  WishlistBook copyWith({
    String? title,
    String? author,
    String? rentPrice,
    String? imageUrl,
  }) {
    return WishlistBook(
      title: title ?? this.title,
      author: author ?? this.author,
      rentPrice: rentPrice ?? this.rentPrice,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'author': author,
    'rentPrice': rentPrice,
    'imageUrl': imageUrl,
  };

  factory WishlistBook.fromJson(Map<String, dynamic> json) => WishlistBook(
    title: json['title'] as String,
    author: json['author'] as String,
    rentPrice: json['rentPrice'] as String,
    imageUrl: json['imageUrl'] as String,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WishlistBook &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          author == other.author &&
          rentPrice == other.rentPrice &&
          imageUrl == other.imageUrl;

  @override
  int get hashCode => Object.hash(title, author, rentPrice, imageUrl);
}
