import 'book_availability_location.dart';
import 'book_review.dart';

class BookDetails {
  final String id;
  final int? bookId;
  final int listingId;
  final int listingTypeId;
  final String listingTypeName;
  final String condition;
  final double securityMoney;
  final int stockQuantity;
  final bool isPhysicalAvailable;
  final bool isOnlineAvailable;
  final List<String> images;
  final String title;
  final String author;
  final String vendor;
  final String category;
  final double buyPrice;
  final double rentPrice;
  final double rating;
  final int reviewsCount;
  final int pages;
  final String language;
  final String publisher;
  final String publishedDate;
  final String edition;
  final String summary;
  final String extraSummary;
  final String? coverImageUrl;
  final bool isFavorite;
  final bool reviewsRequireAuth;
  final List<BookReview> reviews;
  final List<BookAvailabilityLocation> availabilityLocations;
  final double? latitude;
  final double? longitude;

  const BookDetails({
    required this.id,
    this.bookId,
    required this.listingId,
    this.listingTypeId = 3,
    this.listingTypeName = '',
    this.condition = '',
    this.securityMoney = 0.0,
    this.stockQuantity = 1,
    this.isPhysicalAvailable = true,
    this.isOnlineAvailable = true,
    this.images = const [],
    required this.title,
    required this.author,
    this.vendor = '',
    this.category = '',
    required this.buyPrice,
    required this.rentPrice,
    this.rating = 0.0,
    this.reviewsCount = 0,
    this.pages = 0,
    this.language = '',
    this.publisher = '',
    this.publishedDate = '',
    this.edition = '',
    this.summary = '',
    this.extraSummary = '',
    this.coverImageUrl,
    this.isFavorite = false,
    this.reviewsRequireAuth = false,
    this.reviews = const [],
    this.availabilityLocations = const [],
    this.latitude,
    this.longitude,
  });

  bool get hasCoordinates => latitude != null && longitude != null;
  bool get isInStock => stockQuantity > 0;

  String get formattedBuyPrice => '₹${buyPrice.toInt()}';
  String get formattedRentPrice => '₹${rentPrice.toInt()}/day';
  String get formattedSecurityMoney => '₹${securityMoney.toInt()}';
  bool get isRentable =>
      (listingTypeId == 2 || listingTypeId == 3) &&
      (rentPrice > 0 || (buyPrice <= 0 && listingTypeId == 2));
  bool get isPurchasable =>
      (listingTypeId == 1 || listingTypeId == 3) &&
      (buyPrice > 0 || (rentPrice <= 0 && listingTypeId == 1));
  bool get hasReviews => reviews.isNotEmpty;
  bool get hasAvailabilityLocations => availabilityLocations.isNotEmpty;

  /// Ordered, deduplicated gallery images combining cover image and extra images.
  List<String> get galleryImages {
    final urls = <String>[];
    final seen = <String>{};
    void addIfValid(String? raw) {
      final trimmed = raw?.trim() ?? '';
      if (trimmed.isNotEmpty && seen.add(trimmed)) {
        urls.add(trimmed);
      }
    }

    addIfValid(coverImageUrl);
    for (final image in images) {
      addIfValid(image);
    }
    return List.unmodifiable(urls);
  }

  BookDetails copyWith({
    String? id,
    int? bookId,
    int? listingId,
    int? listingTypeId,
    String? listingTypeName,
    String? condition,
    double? securityMoney,
    int? stockQuantity,
    bool? isPhysicalAvailable,
    bool? isOnlineAvailable,
    List<String>? images,
    String? title,
    String? author,
    String? vendor,
    String? category,
    double? buyPrice,
    double? rentPrice,
    double? rating,
    int? reviewsCount,
    int? pages,
    String? language,
    String? publisher,
    String? publishedDate,
    String? edition,
    String? summary,
    String? extraSummary,
    String? coverImageUrl,
    bool? isFavorite,
    bool? reviewsRequireAuth,
    List<BookReview>? reviews,
    List<BookAvailabilityLocation>? availabilityLocations,
    double? latitude,
    double? longitude,
  }) {
    return BookDetails(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      listingId: listingId ?? this.listingId,
      listingTypeId: listingTypeId ?? this.listingTypeId,
      listingTypeName: listingTypeName ?? this.listingTypeName,
      condition: condition ?? this.condition,
      securityMoney: securityMoney ?? this.securityMoney,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      isPhysicalAvailable: isPhysicalAvailable ?? this.isPhysicalAvailable,
      isOnlineAvailable: isOnlineAvailable ?? this.isOnlineAvailable,
      images: images ?? this.images,
      title: title ?? this.title,
      author: author ?? this.author,
      vendor: vendor ?? this.vendor,
      category: category ?? this.category,
      buyPrice: buyPrice ?? this.buyPrice,
      rentPrice: rentPrice ?? this.rentPrice,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      pages: pages ?? this.pages,
      language: language ?? this.language,
      publisher: publisher ?? this.publisher,
      publishedDate: publishedDate ?? this.publishedDate,
      edition: edition ?? this.edition,
      summary: summary ?? this.summary,
      extraSummary: extraSummary ?? this.extraSummary,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      isFavorite: isFavorite ?? this.isFavorite,
      reviewsRequireAuth: reviewsRequireAuth ?? this.reviewsRequireAuth,
      reviews: reviews ?? this.reviews,
      availabilityLocations:
          availabilityLocations ?? this.availabilityLocations,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (bookId != null) 'bookId': bookId,
      'listingId': listingId,
      'listingTypeId': listingTypeId,
      'listingTypeName': listingTypeName,
      'condition': condition,
      'securityMoney': securityMoney,
      'stockQuantity': stockQuantity,
      'isPhysicalAvailable': isPhysicalAvailable,
      'isOnlineAvailable': isOnlineAvailable,
      'images': images,
      'title': title,
      'author': author,
      'vendor': vendor,
      'category': category,
      'buyPrice': buyPrice,
      'rentPrice': rentPrice,
      'rating': rating,
      'reviewsCount': reviewsCount,
      'pages': pages,
      'language': language,
      'publisher': publisher,
      'publishedDate': publishedDate,
      'edition': edition,
      'summary': summary,
      'extraSummary': extraSummary,
      'coverImageUrl': coverImageUrl,
      'isFavorite': isFavorite,
      'reviewsRequireAuth': reviewsRequireAuth,
      'reviews': reviews.map((r) => r.toJson()).toList(),
      'availabilityLocations':
          availabilityLocations.map((l) => l.toJson()).toList(),
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
    };
  }

  factory BookDetails.fromJson(Map<String, dynamic> json) {
    return BookDetails(
      id: json['id'] as String? ?? 'book-${json['listingId'] ?? 0}',
      bookId: json['bookId'] as int?,
      listingId: json['listingId'] as int? ?? 0,
      listingTypeId: json['listingTypeId'] as int? ?? 3,
      listingTypeName: json['listingTypeName'] as String? ?? '',
      condition: json['condition'] as String? ?? '',
      securityMoney: (json['securityMoney'] as num?)?.toDouble() ?? 0.0,
      stockQuantity: json['stockQuantity'] as int? ?? 1,
      isPhysicalAvailable: json['isPhysicalAvailable'] as bool? ?? true,
      isOnlineAvailable: json['isOnlineAvailable'] as bool? ?? true,
      images: (json['images'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      title: json['title'] as String? ?? '',
      author: json['author'] as String? ?? '',
      vendor: json['vendor'] as String? ?? '',
      category: json['category'] as String? ?? '',
      buyPrice: (json['buyPrice'] as num?)?.toDouble() ?? 0.0,
      rentPrice: (json['rentPrice'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: json['reviewsCount'] as int? ?? 0,
      pages: json['pages'] as int? ?? 0,
      language: json['language'] as String? ?? '',
      publisher: json['publisher'] as String? ?? '',
      publishedDate: json['publishedDate'] as String? ?? '',
      edition: json['edition'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      extraSummary: json['extraSummary'] as String? ?? '',
      coverImageUrl: json['coverImageUrl'] as String?,
      isFavorite: json['isFavorite'] as bool? ?? false,
      reviewsRequireAuth: json['reviewsRequireAuth'] as bool? ?? false,
      reviews: (json['reviews'] as List<dynamic>?)
              ?.map((e) => BookReview.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      availabilityLocations: (json['availabilityLocations'] as List<dynamic>?)
              ?.map((e) => BookAvailabilityLocation.fromJson(
                  e as Map<String, dynamic>))
              .toList() ??
          const [],
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookDetails &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          bookId == other.bookId &&
          listingId == other.listingId &&
          listingTypeId == other.listingTypeId &&
          stockQuantity == other.stockQuantity &&
          title == other.title &&
          author == other.author &&
          vendor == other.vendor &&
          category == other.category &&
          buyPrice == other.buyPrice &&
          rentPrice == other.rentPrice &&
          rating == other.rating &&
          reviewsCount == other.reviewsCount &&
          pages == other.pages &&
          language == other.language &&
          publisher == other.publisher &&
          publishedDate == other.publishedDate &&
          edition == other.edition &&
          summary == other.summary &&
          extraSummary == other.extraSummary &&
          coverImageUrl == other.coverImageUrl &&
          isFavorite == other.isFavorite &&
          reviewsRequireAuth == other.reviewsRequireAuth;

  @override
  int get hashCode => Object.hashAll([
        id,
        bookId,
        listingId,
        listingTypeId,
        stockQuantity,
        title,
        author,
        vendor,
        category,
        buyPrice,
        rentPrice,
        rating,
        reviewsCount,
        pages,
        language,
        publisher,
        publishedDate,
        edition,
        summary,
        extraSummary,
        coverImageUrl,
        isFavorite,
        reviewsRequireAuth,
      ]);
}
