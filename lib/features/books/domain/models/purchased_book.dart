/// Pure Dart domain model representing a book purchased by the user.
class PurchasedBook {
  final int? listingId;
  final int? bookId;
  final String title;
  final String author;
  final String purchasedOn;
  final String imageUrl;

  const PurchasedBook({
    this.listingId,
    this.bookId,
    required this.title,
    required this.author,
    required this.purchasedOn,
    required this.imageUrl,
  });

  PurchasedBook copyWith({
    int? listingId,
    int? bookId,
    String? title,
    String? author,
    String? purchasedOn,
    String? imageUrl,
  }) {
    return PurchasedBook(
      listingId: listingId ?? this.listingId,
      bookId: bookId ?? this.bookId,
      title: title ?? this.title,
      author: author ?? this.author,
      purchasedOn: purchasedOn ?? this.purchasedOn,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  Map<String, dynamic> toJson() => {
    if (listingId != null) 'listingId': listingId,
    if (bookId != null) 'bookId': bookId,
    'title': title,
    'author': author,
    'purchasedOn': purchasedOn,
    'imageUrl': imageUrl,
  };

  factory PurchasedBook.fromJson(Map<String, dynamic> json) => PurchasedBook(
    listingId: json['listingId'] as int?,
    bookId: json['bookId'] as int?,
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
          listingId == other.listingId &&
          bookId == other.bookId &&
          title == other.title &&
          author == other.author &&
          purchasedOn == other.purchasedOn &&
          imageUrl == other.imageUrl;

  @override
  int get hashCode =>
      Object.hash(listingId, bookId, title, author, purchasedOn, imageUrl);
}
