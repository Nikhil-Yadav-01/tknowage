/// Pure Dart domain model representing a partner cafe in the Explore feed.
class CafeItem {
  final String name;
  final String distance;
  final String rating;
  final String description;
  final String books;
  final String imageUrl;

  const CafeItem({
    required this.name,
    required this.distance,
    required this.rating,
    required this.description,
    required this.books,
    required this.imageUrl,
  });

  CafeItem copyWith({
    String? name,
    String? distance,
    String? rating,
    String? description,
    String? books,
    String? imageUrl,
  }) {
    return CafeItem(
      name: name ?? this.name,
      distance: distance ?? this.distance,
      rating: rating ?? this.rating,
      description: description ?? this.description,
      books: books ?? this.books,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'distance': distance,
    'rating': rating,
    'description': description,
    'books': books,
    'imageUrl': imageUrl,
  };

  factory CafeItem.fromJson(Map<String, dynamic> json) => CafeItem(
    name: json['name'] as String,
    distance: json['distance'] as String,
    rating: json['rating'] as String,
    description: json['description'] as String,
    books: json['books'] as String,
    imageUrl: json['imageUrl'] as String,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CafeItem &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          distance == other.distance &&
          rating == other.rating &&
          description == other.description &&
          books == other.books &&
          imageUrl == other.imageUrl;

  @override
  int get hashCode => Object.hash(
    name,
    distance,
    rating,
    description,
    books,
    imageUrl,
  );
}
