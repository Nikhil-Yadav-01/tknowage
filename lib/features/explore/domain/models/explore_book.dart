/// Pure Dart domain model representing a trending book in the Explore feed.
class ExploreBook {
  final String title;
  final String author;
  final String rentPrice;
  final String rating;
  final String rentals;
  final String imageUrl;

  const ExploreBook({
    required this.title,
    required this.author,
    required this.rentPrice,
    required this.rating,
    required this.rentals,
    required this.imageUrl,
  });

  ExploreBook copyWith({
    String? title,
    String? author,
    String? rentPrice,
    String? rating,
    String? rentals,
    String? imageUrl,
  }) {
    return ExploreBook(
      title: title ?? this.title,
      author: author ?? this.author,
      rentPrice: rentPrice ?? this.rentPrice,
      rating: rating ?? this.rating,
      rentals: rentals ?? this.rentals,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'author': author,
    'rentPrice': rentPrice,
    'rating': rating,
    'rentals': rentals,
    'imageUrl': imageUrl,
  };

  factory ExploreBook.fromJson(Map<String, dynamic> json) => ExploreBook(
    title: json['title'] as String,
    author: json['author'] as String,
    rentPrice: json['rentPrice'] as String,
    rating: json['rating'] as String,
    rentals: json['rentals'] as String,
    imageUrl: json['imageUrl'] as String,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExploreBook &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          author == other.author &&
          rentPrice == other.rentPrice &&
          rating == other.rating &&
          rentals == other.rentals &&
          imageUrl == other.imageUrl;

  @override
  int get hashCode => Object.hash(
    title,
    author,
    rentPrice,
    rating,
    rentals,
    imageUrl,
  );
}
