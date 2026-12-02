// Explore, Discovery & Recommendation DTOs
// Matches https://api.tknowage.in/api/books/nearby and /api/ReaderRecommendation/*

import '../../../../core/network/api_endpoints.dart';

int? _readOptionalInt(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is num) return value.toInt();
    if (value is String) {
      final parsed = int.tryParse(value.trim());
      if (parsed != null) return parsed;
    }
  }
  return null;
}

double? _readOptionalDouble(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is num) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value.trim());
      if (parsed != null) return parsed;
    }
  }
  return null;
}

String? _readOptionalString(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    if (value is num) return value.toString();
  }
  return null;
}

bool? _readOptionalBool(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final lower = value.trim().toLowerCase();
      if (lower == 'true' || lower == '1') return true;
      if (lower == 'false' || lower == '0') return false;
    }
  }
  return null;
}

/// DTO representing a nearby catalog listing returned by `GET /api/books/nearby`.
class ExploreListingDto {
  final int bookId;
  final int listingId;
  final String title;
  final String author;
  final String coverImage;
  final int? categoryId;
  final String? categoryName;
  final double price;
  final double rentPerDay;
  final double securityMoney;
  final int? listingTypeId;
  final String? listingTypeName;
  final String? condition;
  final bool isOnlineAvailable;
  final bool isPhysicalAvailable;
  final double? latitude;
  final double? longitude;
  final int stockQuantity;
  final double? distanceKm;
  final String? vendor;
  final double? rating;
  final int? reviewCount;
  final int? rentalsCount;

  const ExploreListingDto({
    required this.bookId,
    required this.listingId,
    required this.title,
    required this.author,
    required this.coverImage,
    this.categoryId,
    this.categoryName,
    required this.price,
    required this.rentPerDay,
    this.securityMoney = 0.0,
    this.listingTypeId,
    this.listingTypeName,
    this.condition,
    this.isOnlineAvailable = true,
    this.isPhysicalAvailable = true,
    this.latitude,
    this.longitude,
    this.stockQuantity = 0,
    this.distanceKm,
    this.vendor,
    this.rating,
    this.reviewCount,
    this.rentalsCount,
  });

  factory ExploreListingDto.fromJson(Map<String, dynamic> json) {
    final rawCover = _readOptionalString(
      json,
      const ['coverImage', 'CoverImage', 'coverImageUrl', 'imageUrl'],
    );
    return ExploreListingDto(
      bookId: _readOptionalInt(json, const ['bookId', 'BookId']) ?? 0,
      listingId: _readOptionalInt(json, const ['listingId', 'ListingId']) ?? 0,
      title: _readOptionalString(json, const ['title', 'Title', 'bookTitle']) ?? '',
      author: _readOptionalString(json, const ['author', 'Author', 'authorName']) ?? '',
      coverImage: ApiEndpoints.resolveMediaUrl(rawCover),
      categoryId: _readOptionalInt(json, const ['categoryId', 'CategoryId']),
      categoryName: _readOptionalString(
        json,
        const ['categoryName', 'CategoryName', 'category'],
      ),
      price: _readOptionalDouble(json, const ['price', 'Price', 'buyPrice']) ?? 0.0,
      rentPerDay:
          _readOptionalDouble(json, const ['rentPerDay', 'RentPerDay', 'rentPrice']) ??
              0.0,
      securityMoney:
          _readOptionalDouble(json, const ['securityMoney', 'SecurityMoney']) ?? 0.0,
      listingTypeId: _readOptionalInt(
        json,
        const ['listingTypeId', 'ListingTypeId', 'listingType', 'ListingType'],
      ),
      listingTypeName: _readOptionalString(
        json,
        const ['listingTypeName', 'ListingTypeName', 'listingType'],
      ),
      condition: normalizeConditionLabel(
        _readOptionalString(json, const ['condition', 'Condition', 'bookCondition']),
      ),
      isOnlineAvailable:
          _readOptionalBool(json, const ['isOnlineAvailable', 'IsOnlineAvailable']) ??
              true,
      isPhysicalAvailable:
          _readOptionalBool(json, const ['isPhysicalAvailable', 'IsPhysicalAvailable']) ??
              true,
      latitude: _readOptionalDouble(json, const ['latitude', 'Latitude', 'lat']),
      longitude: _readOptionalDouble(
        json,
        const ['longitude', 'Longitude', 'lon', 'lng'],
      ),
      stockQuantity:
          _readOptionalInt(json, const ['stockQuantity', 'StockQuantity', 'stock']) ??
              0,
      distanceKm: _readOptionalDouble(json, const ['distanceKm', 'DistanceKm']),
      vendor: _readOptionalString(
        json,
        const ['vendor', 'vendorName', 'sellerName', 'locationName'],
      ),
      rating: _readOptionalDouble(json, const ['rating', 'Rating', 'averageRating']),
      reviewCount: _readOptionalInt(json, const ['reviewCount', 'reviewsCount']),
      rentalsCount: _readOptionalInt(json, const ['rentalsCount', 'rentalCount']),
    );
  }

  /// Resolves the canonical listing type:
  /// `1` = Sale, `2` = Rent, `3` = Sale & Rent.
  int get resolvedListingTypeId {
    if (listingTypeId != null && listingTypeId! >= 1 && listingTypeId! <= 3) {
      return listingTypeId!;
    }
    final lower = listingTypeName?.trim().toLowerCase() ?? '';
    final hasSale = lower.contains('sale') || lower.contains('buy');
    final hasRent = lower.contains('rent');
    if (hasSale && hasRent) return 3;
    if (hasRent) return 2;
    if (hasSale) return 1;
    if (price > 0 && rentPerDay > 0) return 3;
    if (rentPerDay > 0) return 2;
    return 1;
  }

  bool get isPurchasable =>
      (resolvedListingTypeId == 1 || resolvedListingTypeId == 3) && price > 0;

  bool get isRentable =>
      (resolvedListingTypeId == 2 || resolvedListingTypeId == 3) && rentPerDay > 0;

  String get displayListingType {
    switch (resolvedListingTypeId) {
      case 1:
        return 'Sale';
      case 2:
        return 'Rent';
      case 3:
        return 'Sale & Rent';
      default:
        return 'Sale';
    }
  }

  /// Normalizes backend condition strings (e.g., `"old"`, `"Old "`, `"new"`).
  static String? normalizeConditionLabel(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final lower = trimmed.toLowerCase();
    if (lower == 'new' || lower == 'newbook') return 'New';
    if (lower == 'like new' || lower == 'likenew') return 'Like New';
    if (lower == 'good') return 'Good';
    if (lower == 'old') return 'Old';
    if (lower == 'used') return 'Used';
    return trimmed[0].toUpperCase() + trimmed.substring(1);
  }
}

class RecommendationItemDto {
  final int bookId;
  final String title;
  final String author;
  final String? coverImage;
  final String? category;
  final double? rating;
  final String? reason;

  const RecommendationItemDto({
    required this.bookId,
    required this.title,
    required this.author,
    this.coverImage,
    this.category,
    this.rating,
    this.reason,
  });

  factory RecommendationItemDto.fromJson(Map<String, dynamic> json) {
    return RecommendationItemDto(
      bookId: json['bookId'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      author: json['author'] as String? ?? '',
      coverImage: json['coverImage'] as String?,
      category: json['category'] as String?,
      rating: (json['rating'] as num?)?.toDouble(),
      reason: json['reason'] as String?,
    );
  }
}
