import 'dart:typed_data';

/// Pure Dart option returned by `GET /api/books/categorie`.
class BookCategoryOption {
  final int id;
  final String name;

  const BookCategoryOption({
    required this.id,
    required this.name,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookCategoryOption &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name;

  @override
  int get hashCode => Object.hash(id, name);
}

/// Pure Dart option returned by `GET /api/books/ListingType`.
class ListingTypeOption {
  final int id;
  final String name;
  final String description;

  const ListingTypeOption({
    required this.id,
    required this.name,
    this.description = '',
  });

  /// Whether this listing type supports a purchase price (`Sale` or `SaleAndRent`).
  bool get allowsSale => id == 1 || id == 3;

  /// Whether this listing type supports a daily rent (`Rent` or `SaleAndRent`).
  bool get allowsRent => id == 2 || id == 3;

  /// Whether this listing type represents a free donation (`Donation`).
  bool get isDonation => id == 4;

  /// User-facing label formatted for chips and headings.
  String get displayLabel {
    final trimmed = name.trim();
    if (trimmed.toLowerCase() == 'saleandrent') return 'Sale & Rent';
    return trimmed;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ListingTypeOption &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          description == other.description;

  @override
  int get hashCode => Object.hash(id, name, description);
}

/// Binary payload for uploading a newly picked cover or gallery image.
class ListingImageUpload {
  final Uint8List bytes;
  final String fileName;

  const ListingImageUpload({
    required this.bytes,
    required this.fileName,
  });
}

/// Full hydrated listing state loaded from `GET /api/books/details/{listingId}`
/// before editing or soft-removing a listing so existing fields are preserved.
class ListingEditDraft {
  final int listingId;
  final String title;
  final String author;
  final String status;
  final String? rejectionReason;
  final double price;
  final double? rentPerDay;
  final int listingTypeId;
  final String? condition;
  final bool isOnlineAvailable;
  final bool isPhysicalAvailable;
  final double latitude;
  final double longitude;
  final int stock;
  final String? coverImage;
  final List<String> images;
  final String? description;

  const ListingEditDraft({
    required this.listingId,
    required this.title,
    required this.author,
    required this.status,
    this.rejectionReason,
    required this.price,
    this.rentPerDay,
    required this.listingTypeId,
    this.condition,
    this.isOnlineAvailable = true,
    this.isPhysicalAvailable = true,
    required this.latitude,
    required this.longitude,
    required this.stock,
    this.coverImage,
    this.images = const [],
    this.description,
  });

  bool get hasValidCoordinates =>
      (latitude.abs() > 0.0001 || longitude.abs() > 0.0001) &&
      latitude.abs() <= 90 &&
      longitude.abs() <= 180;
}
