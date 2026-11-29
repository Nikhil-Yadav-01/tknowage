/// Pure Dart domain model representing a partner cafe in the Explore feed.
class CafeItem {
  final String name;
  final String distance;
  final String rating;
  final String description;
  final String books;
  final String imageUrl;
  final double? latitude;
  final double? longitude;

  const CafeItem({
    required this.name,
    required this.distance,
    required this.rating,
    required this.description,
    required this.books,
    required this.imageUrl,
    this.latitude,
    this.longitude,
  });

  bool get hasCoordinates => latitude != null && longitude != null;

  CafeItem copyWith({
    String? name,
    String? distance,
    String? rating,
    String? description,
    String? books,
    String? imageUrl,
    double? latitude,
    double? longitude,
  }) {
    return CafeItem(
      name: name ?? this.name,
      distance: distance ?? this.distance,
      rating: rating ?? this.rating,
      description: description ?? this.description,
      books: books ?? this.books,
      imageUrl: imageUrl ?? this.imageUrl,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'distance': distance,
    'rating': rating,
    'description': description,
    'books': books,
    'imageUrl': imageUrl,
    if (latitude != null) 'latitude': latitude,
    if (longitude != null) 'longitude': longitude,
  };

  factory CafeItem.fromJson(Map<String, dynamic> json) => CafeItem(
    name: json['name'] as String,
    distance: json['distance'] as String,
    rating: json['rating'] as String,
    description: json['description'] as String,
    books: json['books'] as String,
    imageUrl: json['imageUrl'] as String,
    latitude: (json['latitude'] as num?)?.toDouble(),
    longitude: (json['longitude'] as num?)?.toDouble(),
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
          imageUrl == other.imageUrl &&
          latitude == other.latitude &&
          longitude == other.longitude;

  @override
  int get hashCode => Object.hash(
    name,
    distance,
    rating,
    description,
    books,
    imageUrl,
    latitude,
    longitude,
  );
}
