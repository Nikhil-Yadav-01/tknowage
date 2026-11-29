class CafeItem {
  final String name;
  final String address;
  final String rating;
  final String books;
  final String badge;
  final String imageUrl;
  final double? latitude;
  final double? longitude;

  const CafeItem({
    required this.name,
    required this.address,
    required this.rating,
    required this.books,
    required this.badge,
    required this.imageUrl,
    this.latitude,
    this.longitude,
  });

  bool get hasCoordinates => latitude != null && longitude != null;

  CafeItem copyWith({
    String? name,
    String? address,
    String? rating,
    String? books,
    String? badge,
    String? imageUrl,
    double? latitude,
    double? longitude,
  }) {
    return CafeItem(
      name: name ?? this.name,
      address: address ?? this.address,
      rating: rating ?? this.rating,
      books: books ?? this.books,
      badge: badge ?? this.badge,
      imageUrl: imageUrl ?? this.imageUrl,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'address': address,
    'rating': rating,
    'books': books,
    'badge': badge,
    'imageUrl': imageUrl,
    if (latitude != null) 'latitude': latitude,
    if (longitude != null) 'longitude': longitude,
  };

  factory CafeItem.fromJson(Map<String, dynamic> json) => CafeItem(
    name: json['name'] as String,
    address: json['address'] as String,
    rating: json['rating'] as String,
    books: json['books'] as String,
    badge: json['badge'] as String,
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
          address == other.address &&
          rating == other.rating &&
          books == other.books &&
          badge == other.badge &&
          imageUrl == other.imageUrl &&
          latitude == other.latitude &&
          longitude == other.longitude;

  @override
  int get hashCode => Object.hash(
    name,
    address,
    rating,
    books,
    badge,
    imageUrl,
    latitude,
    longitude,
  );
}
