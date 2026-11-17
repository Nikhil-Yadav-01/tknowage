class BookItem {
  final String title;
  final String author;
  final String imageUrl;

  const BookItem({
    required this.title,
    required this.author,
    required this.imageUrl,
  });

  BookItem copyWith({
    String? title,
    String? author,
    String? imageUrl,
  }) {
    return BookItem(
      title: title ?? this.title,
      author: author ?? this.author,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'author': author,
    'imageUrl': imageUrl,
  };

  factory BookItem.fromJson(Map<String, dynamic> json) => BookItem(
    title: json['title'] as String,
    author: json['author'] as String,
    imageUrl: json['imageUrl'] as String,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookItem &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          author == other.author &&
          imageUrl == other.imageUrl;

  @override
  int get hashCode => Object.hash(title, author, imageUrl);
}
