enum ListingStatus { available, rentedOut, pending, rejected }

/// Pure Dart domain model representing a book listed for peer rental in My Books.
class ListedBook {
  final int? listingId;
  final int? bookId;
  final String title;
  final String? author;
  final String location;
  final String status;
  final String earned;
  final String imageUrl;
  final ListingStatus type;
  final double? price;
  final double? rentPerDay;
  final int? listingTypeId;
  final String? listingTypeName;
  final String? condition;
  final int? stockQuantity;
  final double? latitude;
  final double? longitude;
  final String? rejectionReason;
  final bool? isOnlineAvailable;
  final bool? isPhysicalAvailable;

  const ListedBook({
    this.listingId,
    this.bookId,
    required this.title,
    this.author,
    required this.location,
    required this.status,
    required this.earned,
    required this.imageUrl,
    required this.type,
    this.price,
    this.rentPerDay,
    this.listingTypeId,
    this.listingTypeName,
    this.condition,
    this.stockQuantity,
    this.latitude,
    this.longitude,
    this.rejectionReason,
    this.isOnlineAvailable,
    this.isPhysicalAvailable,
  });

  bool get _isDonation {
    final lower = listingTypeName?.trim().toLowerCase() ?? '';
    return lower.contains('donat');
  }

  /// Human-readable listing type label (`Sale`, `Rent`, `Sale & Rent`, `Donation`), or `null` if unknown.
  String? get listingTypeLabel {
    final cleanName = listingTypeName?.trim() ?? '';
    if (cleanName.isNotEmpty) {
      final lower = cleanName.toLowerCase();
      if (lower.contains('donat')) return 'Donation';
      if (lower.contains('sale') && lower.contains('rent')) return 'Sale & Rent';
      if (lower.contains('rent')) return 'Rent';
      if (lower.contains('sale') || lower.contains('buy')) return 'Sale';
      return cleanName;
    }
    return switch (listingTypeId) {
      1 => 'Sale',
      2 => 'Rent',
      3 => 'Sale & Rent',
      _ => null,
    };
  }

  /// Shows sale price only when listing allows purchase and `price > 0`.
  bool get showSalePrice =>
      !_isDonation && listingTypeId != 2 && (price ?? 0) > 0;

  /// Shows rent rate only when listing allows rental and `rentPerDay > 0`.
  bool get showRentPrice =>
      !_isDonation && listingTypeId != 1 && (rentPerDay ?? 0) > 0;

  /// Human-readable availability summary from server flags.
  String? get availabilityLabel {
    if (isOnlineAvailable == null && isPhysicalAvailable == null) return null;
    final online = isOnlineAvailable ?? false;
    final physical = isPhysicalAvailable ?? false;
    if (online && physical) return 'Online & Physical';
    if (online) return 'Online only';
    if (physical) return 'Physical only';
    return null;
  }

  ListedBook copyWith({
    int? listingId,
    int? bookId,
    String? title,
    String? author,
    String? location,
    String? status,
    String? earned,
    String? imageUrl,
    ListingStatus? type,
    double? price,
    double? rentPerDay,
    int? listingTypeId,
    String? listingTypeName,
    String? condition,
    int? stockQuantity,
    double? latitude,
    double? longitude,
    String? rejectionReason,
    bool? isOnlineAvailable,
    bool? isPhysicalAvailable,
  }) {
    return ListedBook(
      listingId: listingId ?? this.listingId,
      bookId: bookId ?? this.bookId,
      title: title ?? this.title,
      author: author ?? this.author,
      location: location ?? this.location,
      status: status ?? this.status,
      earned: earned ?? this.earned,
      imageUrl: imageUrl ?? this.imageUrl,
      type: type ?? this.type,
      price: price ?? this.price,
      rentPerDay: rentPerDay ?? this.rentPerDay,
      listingTypeId: listingTypeId ?? this.listingTypeId,
      listingTypeName: listingTypeName ?? this.listingTypeName,
      condition: condition ?? this.condition,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      isOnlineAvailable: isOnlineAvailable ?? this.isOnlineAvailable,
      isPhysicalAvailable: isPhysicalAvailable ?? this.isPhysicalAvailable,
    );
  }

  Map<String, dynamic> toJson() => {
    if (listingId != null) 'listingId': listingId,
    if (bookId != null) 'bookId': bookId,
    'title': title,
    if (author != null) 'author': author,
    'location': location,
    'status': status,
    'earned': earned,
    'imageUrl': imageUrl,
    'type': type.name,
    if (price != null) 'price': price,
    if (rentPerDay != null) 'rentPerDay': rentPerDay,
    if (listingTypeId != null) 'listingTypeId': listingTypeId,
    if (listingTypeName != null) 'listingTypeName': listingTypeName,
    if (condition != null) 'condition': condition,
    if (stockQuantity != null) 'stockQuantity': stockQuantity,
    if (latitude != null) 'latitude': latitude,
    if (longitude != null) 'longitude': longitude,
    if (rejectionReason != null) 'rejectionReason': rejectionReason,
    if (isOnlineAvailable != null) 'isOnlineAvailable': isOnlineAvailable,
    if (isPhysicalAvailable != null) 'isPhysicalAvailable': isPhysicalAvailable,
  };

  factory ListedBook.fromJson(Map<String, dynamic> json) => ListedBook(
    listingId: json['listingId'] as int?,
    bookId: json['bookId'] as int?,
    title: json['title'] as String,
    author: json['author'] as String?,
    location: json['location'] as String,
    status: json['status'] as String,
    earned: json['earned'] as String,
    imageUrl: json['imageUrl'] as String,
    type: ListingStatus.values.byName(json['type'] as String? ?? 'available'),
    price: (json['price'] as num?)?.toDouble(),
    rentPerDay: (json['rentPerDay'] as num?)?.toDouble(),
    listingTypeId: json['listingTypeId'] as int?,
    listingTypeName: json['listingTypeName'] as String?,
    condition: json['condition'] as String?,
    stockQuantity: json['stockQuantity'] as int?,
    latitude: (json['latitude'] as num?)?.toDouble(),
    longitude: (json['longitude'] as num?)?.toDouble(),
    rejectionReason: json['rejectionReason'] as String?,
    isOnlineAvailable: json['isOnlineAvailable'] as bool?,
    isPhysicalAvailable: json['isPhysicalAvailable'] as bool?,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ListedBook &&
          runtimeType == other.runtimeType &&
          listingId == other.listingId &&
          bookId == other.bookId &&
          title == other.title &&
          author == other.author &&
          location == other.location &&
          status == other.status &&
          earned == other.earned &&
          imageUrl == other.imageUrl &&
          type == other.type &&
          price == other.price &&
          rentPerDay == other.rentPerDay &&
          listingTypeId == other.listingTypeId &&
          listingTypeName == other.listingTypeName &&
          condition == other.condition &&
          stockQuantity == other.stockQuantity &&
          latitude == other.latitude &&
          longitude == other.longitude &&
          rejectionReason == other.rejectionReason &&
          isOnlineAvailable == other.isOnlineAvailable &&
          isPhysicalAvailable == other.isPhysicalAvailable;

  @override
  int get hashCode => Object.hashAll([
    listingId,
    bookId,
    title,
    author,
    location,
    status,
    earned,
    imageUrl,
    type,
    price,
    rentPerDay,
    listingTypeId,
    listingTypeName,
    condition,
    stockQuantity,
    latitude,
    longitude,
    rejectionReason,
    isOnlineAvailable,
    isPhysicalAvailable,
  ]);
}
