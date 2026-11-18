/// Pure Dart domain model representing a book purchased by the user.
class PurchasedBook {
  final String title;
  final String author;
  final String purchasedOn;
  final String imageUrl;

  const PurchasedBook({
    required this.title,
    required this.author,
    required this.purchasedOn,
    required this.imageUrl,
  });

  PurchasedBook copyWith({
    String? title,
    String? author,
    String? purchasedOn,
    String? imageUrl,
  }) {
    return PurchasedBook(
      title: title ?? this.title,
      author: author ?? this.author,
      purchasedOn: purchasedOn ?? this.purchasedOn,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'author': author,
    'purchasedOn': purchasedOn,
    'imageUrl': imageUrl,
  };

  factory PurchasedBook.fromJson(Map<String, dynamic> json) => PurchasedBook(
    title: json['title'] as String,
    author: json['author'] as String,
    purchasedOn: json['purchasedOn'] as String,
    imageUrl: json['imageUrl'] as String,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PurchasedBook &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          author == other.author &&
          purchasedOn == other.purchasedOn &&
          imageUrl == other.imageUrl;

  @override
  int get hashCode => Object.hash(title, author, purchasedOn, imageUrl);
}
