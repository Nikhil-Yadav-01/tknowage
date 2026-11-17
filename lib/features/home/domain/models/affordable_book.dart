class AffordableBook {
  final String title;
  final String price;
  final String imageUrl;

  const AffordableBook({
    required this.title,
    required this.price,
    required this.imageUrl,
  });

  AffordableBook copyWith({
    String? title,
    String? price,
    String? imageUrl,
  }) {
    return AffordableBook(
      title: title ?? this.title,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'price': price,
    'imageUrl': imageUrl,
  };

  factory AffordableBook.fromJson(Map<String, dynamic> json) => AffordableBook(
    title: json['title'] as String,
    price: json['price'] as String,
    imageUrl: json['imageUrl'] as String,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AffordableBook &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          price == other.price &&
          imageUrl == other.imageUrl;

  @override
  int get hashCode => Object.hash(title, price, imageUrl);
}
