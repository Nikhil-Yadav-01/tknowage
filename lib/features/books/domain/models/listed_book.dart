enum ListingStatus { available, rentedOut, pending, rejected }

/// Pure Dart domain model representing a book listed for peer rental in My Books.
class ListedBook {
  final int? listingId;
  final int? bookId;
  final String title;
  final String location;
  final String status;
  final String earned;
  final String imageUrl;
  final ListingStatus type;
  final double? price;
  final double? rentPerDay;
  final int? listingTypeId;
  final String? condition;
  final int? stockQuantity;
  final double? latitude;
  final double? longitude;
  final String? rejectionReason;

  const ListedBook({
    this.listingId,
    this.bookId,
    required this.title,
    required this.location,
    required this.status,
    required this.earned,
    required this.imageUrl,
    required this.type,
    this.price,
    this.rentPerDay,
    this.listingTypeId,
    this.condition,
    this.stockQuantity,
    this.latitude,
    this.longitude,
    this.rejectionReason,
  });

  ListedBook copyWith({
    int? listingId,
    int? bookId,
    String? title,
    String? location,
    String? status,
    String? earned,
    String? imageUrl,
    ListingStatus? type,
    double? price,
    double? rentPerDay,
    int? listingTypeId,
    String? condition,
    int? stockQuantity,
    double? latitude,
    double? longitude,
    String? rejectionReason,
  }) {
    return ListedBook(
      listingId: listingId ?? this.listingId,
      bookId: bookId ?? this.bookId,
      title: title ?? this.title,
      location: location ?? this.location,
      status: status ?? this.status,
      earned: earned ?? this.earned,
      imageUrl: imageUrl ?? this.imageUrl,
      type: type ?? this.type,
      price: price ?? this.price,
      rentPerDay: rentPerDay ?? this.rentPerDay,
      listingTypeId: listingTypeId ?? this.listingTypeId,
      condition: condition ?? this.condition,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }

  Map<String, dynamic> toJson() => {
    if (listingId != null) 'listingId': listingId,
    if (bookId != null) 'bookId': bookId,
    'title': title,
    'location': location,
    'status': status,
    'earned': earned,
    'imageUrl': imageUrl,
    'type': type.name,
    if (price != null) 'price': price,
    if (rentPerDay != null) 'rentPerDay': rentPerDay,
    if (listingTypeId != null) 'listingTypeId': listingTypeId,
    if (condition != null) 'condition': condition,
    if (stockQuantity != null) 'stockQuantity': stockQuantity,
    if (latitude != null) 'latitude': latitude,
    if (longitude != null) 'longitude': longitude,
    if (rejectionReason != null) 'rejectionReason': rejectionReason,
  };

  factory ListedBook.fromJson(Map<String, dynamic> json) => ListedBook(
    listingId: json['listingId'] as int?,
    bookId: json['bookId'] as int?,
    title: json['title'] as String,
    location: json['location'] as String,
    status: json['status'] as String,
    earned: json['earned'] as String,
    imageUrl: json['imageUrl'] as String,
    type: ListingStatus.values.byName(json['type'] as String? ?? 'available'),
    price: (json['price'] as num?)?.toDouble(),
    rentPerDay: (json['rentPerDay'] as num?)?.toDouble(),
    listingTypeId: json['listingTypeId'] as int?,
    condition: json['condition'] as String?,
    stockQuantity: json['stockQuantity'] as int?,
    latitude: (json['latitude'] as num?)?.toDouble(),
    longitude: (json['longitude'] as num?)?.toDouble(),
    rejectionReason: json['rejectionReason'] as String?,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ListedBook &&
          runtimeType == other.runtimeType &&
          listingId == other.listingId &&
          bookId == other.bookId &&
          title == other.title &&
          location == other.location &&
          status == other.status &&
          earned == other.earned &&
          imageUrl == other.imageUrl &&
          type == other.type &&
          price == other.price &&
          rentPerDay == other.rentPerDay &&
          listingTypeId == other.listingTypeId &&
          condition == other.condition &&
          stockQuantity == other.stockQuantity &&
          latitude == other.latitude &&
          longitude == other.longitude &&
          rejectionReason == other.rejectionReason;

  @override
  int get hashCode => Object.hash(
    listingId,
    bookId,
    title,
    location,
    status,
    earned,
    imageUrl,
    type,
    price,
    rentPerDay,
    listingTypeId,
    condition,
    stockQuantity,
    latitude,
    longitude,
    rejectionReason,
  );
}
