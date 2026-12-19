// Book Catalog, Listing, Cart & Wishlist DTOs
// Matches https://api.tknowage.in/api/books/*, /api/cart/*, /api/books/wishlist/*
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/utils/app_formatters.dart';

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

class BookListItemDto {
  final int bookId;
  final String title;
  final String author;
  final String? coverImage;
  final int? categoryId;
  final int listingId;
  final double price;
  final double rentPerDay;
  final double securityMoney;
  final String? listingTypeName;
  final String? condition;
  final bool isOnlineAvailable;
  final bool isPhysicalAvailable;
  final double? latitude;
  final double? longitude;
  final int stockQuantity;
  final double? distanceKm;

  const BookListItemDto({
    required this.bookId,
    required this.title,
    required this.author,
    this.coverImage,
    this.categoryId,
    required this.listingId,
    required this.price,
    required this.rentPerDay,
    required this.securityMoney,
    this.listingTypeName,
    this.condition,
    this.isOnlineAvailable = true,
    this.isPhysicalAvailable = true,
    this.latitude,
    this.longitude,
    this.stockQuantity = 0,
    this.distanceKm,
  });

  factory BookListItemDto.fromJson(Map<String, dynamic> json) {
    return BookListItemDto(
      bookId: json['bookId'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      author: json['author'] as String? ?? '',
      coverImage: json['coverImage'] as String?,
      categoryId: json['categoryId'] as int?,
      listingId: json['listingId'] as int? ?? 0,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      rentPerDay: (json['rentPerDay'] as num?)?.toDouble() ?? 0.0,
      securityMoney: (json['securityMoney'] as num?)?.toDouble() ?? 0.0,
      listingTypeName: json['listingTypeName'] as String?,
      condition: json['condition'] as String?,
      isOnlineAvailable: json['isOnlineAvailable'] as bool? ?? true,
      isPhysicalAvailable: json['isPhysicalAvailable'] as bool? ?? true,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      stockQuantity: json['stockQuantity'] as int? ?? 0,
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
    );
  }
}

class BookDetailsResponseDto {
  final BookDetailDto book;
  final List<BookImageDto> images;

  const BookDetailsResponseDto({
    required this.book,
    required this.images,
  });

  factory BookDetailsResponseDto.fromJson(Map<String, dynamic> json) {
    final dynamic rawBook = json['book'];
    Map<String, dynamic> bookData = const {};
    if (rawBook is List && rawBook.isNotEmpty) {
      final first = rawBook.first;
      if (first is Map<String, dynamic>) {
        bookData = first;
      }
    } else if (rawBook is Map<String, dynamic>) {
      bookData = rawBook;
    } else if (json.containsKey('listingId') && json.containsKey('title')) {
      bookData = json;
    }

    final rawImages = json['images'];
    final imagesData = rawImages is List ? rawImages : const <dynamic>[];
    return BookDetailsResponseDto(
      book: BookDetailDto.fromJson(bookData),
      images: imagesData
          .whereType<Map<String, dynamic>>()
          .map(BookImageDto.fromJson)
          .toList(),
    );
  }
}

class BookDetailDto {
  final int bookId;
  final String title;
  final String author;
  final String? publisher;
  final String? language;
  final String? edition;
  final String? coverImage;
  final String? description;
  final int listingId;
  final double price;
  final double rentPerDay;
  final int? listingTypeId;
  final String? listingTypeName;
  final String? condition;
  final bool isOnlineAvailable;
  final bool isPhysicalAvailable;
  final double? latitude;
  final double? longitude;
  final int stockQuantity;
  final double securityMoney;
  final String? vendor;
  final int? categoryId;
  final String? categoryName;
  final int? pages;
  final String? publishedDate;

  const BookDetailDto({
    required this.bookId,
    required this.title,
    required this.author,
    this.publisher,
    this.language,
    this.edition,
    this.coverImage,
    this.description,
    required this.listingId,
    required this.price,
    required this.rentPerDay,
    this.listingTypeId,
    this.listingTypeName,
    this.condition,
    this.isOnlineAvailable = true,
    this.isPhysicalAvailable = true,
    this.latitude,
    this.longitude,
    this.stockQuantity = 0,
    this.securityMoney = 0.0,
    this.vendor,
    this.categoryId,
    this.categoryName,
    this.pages,
    this.publishedDate,
  });

  factory BookDetailDto.fromJson(Map<String, dynamic> json) {
    final resolvedCover = ApiEndpoints.resolveMediaUrl(
      _readOptionalString(json, const ['coverImage', 'coverImageUrl']),
    );
    return BookDetailDto(
      bookId: _readOptionalInt(json, const ['bookId', 'BookId']) ?? 0,
      title: _readOptionalString(json, const ['title', 'bookTitle']) ?? '',
      author: _readOptionalString(json, const ['author', 'authorName']) ?? '',
      publisher: AppFormatters.sanitizeCorruptedText(
        _readOptionalString(json, const ['publisher']),
      ),
      language: _readOptionalString(json, const ['language']),
      edition: _readOptionalString(json, const ['edition']),
      coverImage: resolvedCover.isNotEmpty ? resolvedCover : null,
      description: _readOptionalString(json, const ['description', 'summary']),
      listingId: _readOptionalInt(json, const ['listingId', 'ListingId']) ?? 0,
      price: _readOptionalDouble(json, const ['price', 'buyPrice']) ?? 0.0,
      rentPerDay:
          _readOptionalDouble(json, const ['rentPerDay', 'rentPrice']) ?? 0.0,
      listingTypeId: _readOptionalInt(
        json,
        const ['listingTypeId', 'listingType', 'ListingTypeId', 'ListingType'],
      ),
      listingTypeName:
          _readOptionalString(json, const ['listingTypeName', 'ListingTypeName']),
      condition: _readOptionalString(json, const ['condition', 'bookCondition']),
      isOnlineAvailable: json['isOnlineAvailable'] as bool? ?? true,
      isPhysicalAvailable: json['isPhysicalAvailable'] as bool? ?? true,
      latitude: _readOptionalDouble(json, const ['latitude', 'lat']),
      longitude: _readOptionalDouble(json, const ['longitude', 'lon', 'lng']),
      stockQuantity:
          _readOptionalInt(json, const ['stockQuantity', 'stock']) ?? 0,
      securityMoney:
          _readOptionalDouble(json, const ['securityMoney']) ?? 0.0,
      vendor: _readOptionalString(
        json,
        const ['vendor', 'vendorName', 'sellerName', 'ownerName'],
      ),
      categoryId: _readOptionalInt(json, const ['categoryId', 'CategoryId']),
      categoryName:
          _readOptionalString(json, const ['categoryName', 'category']),
      pages: _readOptionalInt(json, const ['pages', 'totalPages']),
      publishedDate: _readOptionalString(
        json,
        const ['publishedDate', 'publicationYear'],
      ),
    );
  }
}

class BookImageDto {
  final int id;
  final int listingId;
  final String imageUrl;

  const BookImageDto({
    required this.id,
    required this.listingId,
    required this.imageUrl,
  });

  factory BookImageDto.fromJson(Map<String, dynamic> json) {
    return BookImageDto(
      id: _readOptionalInt(json, const ['id']) ?? 0,
      listingId: _readOptionalInt(json, const ['listingId']) ?? 0,
      imageUrl: ApiEndpoints.resolveMediaUrl(
        _readOptionalString(json, const ['imageUrl', 'url']),
      ),
    );
  }
}

class CategoryDto {
  final int id;
  final String categoryName;

  const CategoryDto({required this.id, required this.categoryName});

  factory CategoryDto.fromJson(Map<String, dynamic> json) {
    return CategoryDto(
      id: json['id'] as int? ?? 0,
      categoryName: json['categoryName'] as String? ?? '',
    );
  }
}

class ListingTypeDto {
  final int listingTypeId;
  final String listingTypeName;
  final String? description;

  const ListingTypeDto({
    required this.listingTypeId,
    required this.listingTypeName,
    this.description,
  });

  factory ListingTypeDto.fromJson(Map<String, dynamic> json) {
    return ListingTypeDto(
      listingTypeId: json['ListingTypeId'] as int? ?? json['listingTypeId'] as int? ?? 0,
      listingTypeName: json['ListingTypeName'] as String? ?? json['listingTypeName'] as String? ?? '',
      description: json['Description'] as String? ?? json['description'] as String?,
    );
  }
}

class CartItemDto {
  final int? id;
  final int? bookId;
  final int listingId;
  final String? title;
  final String? author;
  final String? coverImage;
  final int quantity;
  final int transactionTypeId;
  final int? rentDays;
  final double? rentPerDay;
  final double price;
  final double? subtotal;
  final int? stockQuantity;

  const CartItemDto({
    this.id,
    this.bookId,
    required this.listingId,
    this.title,
    this.author,
    this.coverImage,
    required this.quantity,
    required this.transactionTypeId,
    this.rentDays,
    this.rentPerDay,
    required this.price,
    this.subtotal,
    this.stockQuantity,
  });

  bool get isRental => transactionTypeId == 2;

  factory CartItemDto.fromJson(Map<String, dynamic> json) {
    final txName =
        _readOptionalString(json, const ['transactionTypeName', 'listingTypeName'])
            ?.toLowerCase();
    final rawTxId = _readOptionalInt(json, const ['transactionTypeId']);
    final rentDaysVal = _readOptionalInt(json, const ['rentDays', 'durationDays']);
    final resolvedTxId = rawTxId ??
        ((txName?.contains('rent') ?? false) || (rentDaysVal ?? 0) > 0
            ? 2
            : 1);
    final rawCover = _readOptionalString(
      json,
      const ['coverImage', 'coverImageUrl', 'imageUrl', 'bookImage'],
    );
    final resolvedCover =
        rawCover != null ? ApiEndpoints.resolveMediaUrl(rawCover) : null;
    final rawStock = _readOptionalInt(
      json,
      const ['stockQuantity', 'stock', 'availableStock', 'quantityAvailable'],
    );
    final rawInStock = json['isInStock'] as bool? ?? json['inStock'] as bool?;
    final resolvedStock = rawInStock == false ? 0 : rawStock;

    return CartItemDto(
      id: _readOptionalInt(json, const ['id', 'cartId', 'cartItemId']),
      bookId: _readOptionalInt(json, const ['bookId', 'BookId']),
      listingId:
          _readOptionalInt(json, const ['listingId', 'bookListingId']) ?? 0,
      title: _readOptionalString(json, const ['title', 'bookTitle', 'name']),
      author: _readOptionalString(json, const ['author', 'authorName']),
      coverImage: resolvedCover?.isNotEmpty == true ? resolvedCover : null,
      quantity: (_readOptionalInt(json, const ['quantity', 'qty']) ?? 1)
          .clamp(1, 999),
      transactionTypeId: resolvedTxId,
      rentDays: rentDaysVal,
      rentPerDay: _readOptionalDouble(json, const ['rentPerDay', 'rentPrice']),
      price: _readOptionalDouble(json, const ['price', 'unitPrice']) ?? 0.0,
      subtotal: _readOptionalDouble(
        json,
        const ['subtotal', 'totalAmount', 'totalPrice', 'itemTotal'],
      ),
      stockQuantity: resolvedStock,
    );
  }
}

class CartResponseDto {
  final List<CartItemDto> items;
  final double deliveryFee;
  final double discount;

  const CartResponseDto({
    required this.items,
    this.deliveryFee = 0.0,
    this.discount = 0.0,
  });

  factory CartResponseDto.fromResponse(dynamic data) {
    if (data is List) {
      return CartResponseDto(
        items: data
            .whereType<Map<String, dynamic>>()
            .map(CartItemDto.fromJson)
            .toList(),
      );
    }
    if (data is Map<String, dynamic>) {
      List<Map<String, dynamic>> rawItems = const [];
      for (final key in const ['items', 'cartItems', 'books', 'data']) {
        final candidate = data[key];
        if (candidate is List) {
          rawItems = candidate.whereType<Map<String, dynamic>>().toList();
          break;
        }
      }
      return CartResponseDto(
        items: rawItems.map(CartItemDto.fromJson).toList(),
        deliveryFee: _readOptionalDouble(
              data,
              const ['deliveryFee', 'shippingFee', 'deliveryCharge'],
            ) ??
            0.0,
        discount:
            _readOptionalDouble(data, const ['discount', 'discountAmount']) ??
                0.0,
      );
    }
    return const CartResponseDto(items: []);
  }
}

class WishlistItemDto {
  final int? id;
  final int? bookId;
  final int? listingId;
  final String? title;
  final String? author;
  final String? coverImage;
  final double? price;
  final double? rentPerDay;
  final int? listingTypeId;
  final String? listingTypeName;

  const WishlistItemDto({
    this.id,
    this.bookId,
    this.listingId,
    this.title,
    this.author,
    this.coverImage,
    this.price,
    this.rentPerDay,
    this.listingTypeId,
    this.listingTypeName,
  });

  factory WishlistItemDto.fromJson(Map<String, dynamic> json) {
    final resolvedCover = ApiEndpoints.resolveMediaUrl(
      _readOptionalString(json, const ['coverImage', 'coverImageUrl', 'imageUrl']),
    );
    return WishlistItemDto(
      id: _readOptionalInt(json, const ['id', 'wishlistId']),
      bookId: _readOptionalInt(json, const ['bookId', 'BookId']),
      listingId: _readOptionalInt(json, const ['listingId', 'ListingId']),
      title: _readOptionalString(json, const ['title', 'bookTitle']),
      author: _readOptionalString(json, const ['author', 'authorName']),
      coverImage: resolvedCover.isNotEmpty ? resolvedCover : null,
      price: _readOptionalDouble(json, const ['price', 'buyPrice']),
      rentPerDay: _readOptionalDouble(json, const ['rentPerDay', 'rentPrice']),
      listingTypeId: _readOptionalInt(
        json,
        const ['listingTypeId', 'listingType', 'ListingTypeId', 'ListingType'],
      ),
      listingTypeName: _readOptionalString(
        json,
        const ['listingTypeName', 'ListingTypeName'],
      ),
    );
  }
}

class CouponDto {
  final int? id;
  final String code;
  final String? title;
  final String? description;
  final String? discountType;
  final double discountValue;
  final double minOrderAmount;
  final double maxDiscount;
  final DateTime? expiryDate;

  const CouponDto({
    this.id,
    required this.code,
    this.title,
    this.description,
    this.discountType,
    required this.discountValue,
    this.minOrderAmount = 0.0,
    this.maxDiscount = 0.0,
    this.expiryDate,
  });

  factory CouponDto.fromJson(Map<String, dynamic> json) {
    final rawExpiry = json['expiryDate']?.toString();
    return CouponDto(
      id: _readOptionalInt(json, const ['id', 'couponId']),
      code: json['code'] as String? ?? '',
      title: json['title'] as String?,
      description: json['description'] as String?,
      discountType: json['discountType'] as String?,
      discountValue: (json['discountValue'] as num?)?.toDouble() ?? 0.0,
      minOrderAmount: (json['minOrderAmount'] as num?)?.toDouble() ?? 0.0,
      maxDiscount: (json['maxDiscount'] as num?)?.toDouble() ?? 0.0,
      expiryDate: rawExpiry != null ? DateTime.tryParse(rawExpiry) : null,
    );
  }
}


// ============================================================================
// Lister / Seller Book Management & Donations & Reviews
// ============================================================================

class AddBookRequestDto {
  final String? isbn;
  final String title;
  final String author;
  final String? translatorName;
  final String? publisher;
  final int? categoryId;
  final String? categoryName;
  final String? language;
  final String? edition;
  final String? coverImage;
  final String? description;
  final double price;
  final double? rentPerDay;
  final int listingType; // 1 = Sale, 2 = Rent, 3 = SaleAndRent, 4 = Donation
  final String? condition; // "New", "Good", "Fair", "Old"
  final bool isOnlineAvailable;
  final bool isPhysicalAvailable;
  final double latitude;
  final double longitude;
  final int stock;
  final List<String> images;

  const AddBookRequestDto({
    this.isbn,
    required this.title,
    required this.author,
    this.translatorName,
    this.publisher,
    this.categoryId,
    this.categoryName,
    this.language,
    this.edition,
    this.coverImage,
    this.description,
    required this.price,
    this.rentPerDay,
    required this.listingType,
    this.condition,
    this.isOnlineAvailable = true,
    this.isPhysicalAvailable = true,
    required this.latitude,
    required this.longitude,
    required this.stock,
    this.images = const [],
  });

  AddBookRequestDto copyWith({
    int? categoryId,
    double? latitude,
    double? longitude,
  }) {
    return AddBookRequestDto(
      isbn: isbn,
      title: title,
      author: author,
      translatorName: translatorName,
      publisher: publisher,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName,
      language: language,
      edition: edition,
      coverImage: coverImage,
      description: description,
      price: price,
      rentPerDay: rentPerDay,
      listingType: listingType,
      condition: condition,
      isOnlineAvailable: isOnlineAvailable,
      isPhysicalAvailable: isPhysicalAvailable,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      stock: stock,
      images: images,
    );
  }

  Map<String, dynamic> toJson() => {
    if (isbn != null) 'isbn': isbn,
    'title': title,
    'author': author,
    if (translatorName != null) 'translatorName': translatorName,
    if (publisher != null) 'publisher': publisher,
    if (categoryId != null) 'categoryId': categoryId,
    if (language != null) 'language': language,
    if (edition != null) 'edition': edition,
    if (coverImage != null) 'coverImage': coverImage,
    if (description != null) 'description': description,
    'price': price,
    if (rentPerDay != null) 'rentPerDay': rentPerDay,
    'listingType': listingType,
    if (condition != null) 'condition': condition,
    'isOnlineAvailable': isOnlineAvailable,
    'isPhysicalAvailable': isPhysicalAvailable,
    'latitude': latitude,
    'longitude': longitude,
    'stock': stock,
    'images': images,
  };
}

class UpdateListingRequestDto {
  final double price;
  final double? rentPerDay;
  final int listingTypeId;
  final String? condition;
  final bool isOnlineAvailable;
  final bool isPhysicalAvailable;
  final double latitude;
  final double longitude;
  final int stock;
  final List<String> images;
  final String? coverImage;
  final String? description;

  const UpdateListingRequestDto({
    required this.price,
    this.rentPerDay,
    required this.listingTypeId,
    this.condition,
    this.isOnlineAvailable = true,
    this.isPhysicalAvailable = true,
    required this.latitude,
    required this.longitude,
    required this.stock,
    this.images = const [],
    this.coverImage,
    this.description,
  });

  Map<String, dynamic> toJson() => {
    'price': price,
    if (rentPerDay != null) 'rentPerDay': rentPerDay,
    'listingTypeId': listingTypeId,
    if (condition != null) 'condition': condition,
    'isOnlineAvailable': isOnlineAvailable,
    'isPhysicalAvailable': isPhysicalAvailable,
    'latitude': latitude,
    'longitude': longitude,
    'stock': stock,
    'images': images,
    if (coverImage != null) 'coverImage': coverImage,
    if (description != null) 'description': description,
  };
}

class BookReviewItemDto {
  final int? id;
  final int bookId;
  final String? userName;
  final String? avatarUrl;
  final double rating;
  final String? comment;
  final DateTime? createdAt;

  const BookReviewItemDto({
    this.id,
    required this.bookId,
    this.userName,
    this.avatarUrl,
    required this.rating,
    this.comment,
    this.createdAt,
  });

  factory BookReviewItemDto.fromJson(Map<String, dynamic> json) {
    final rawCreated = _readOptionalString(
      json,
      const ['createdAt', 'CreatedAt', 'reviewDate', 'date'],
    );
    return BookReviewItemDto(
      id: _readOptionalInt(json, const ['id', 'reviewId']),
      bookId: _readOptionalInt(json, const ['bookId', 'BookId']) ?? 0,
      userName: _readOptionalString(
        json,
        const ['userName', 'name', 'authorName', 'reviewerName', 'fullName'],
      ),
      avatarUrl: _readOptionalString(json, const ['avatarUrl', 'profileImage']),
      rating: (_readOptionalDouble(json, const ['rating', 'Rating', 'stars']) ??
              5.0)
          .clamp(1.0, 5.0),
      comment: _readOptionalString(json, const ['comment', 'Comment', 'reviewText', 'review']),
      createdAt: rawCreated != null ? DateTime.tryParse(rawCreated) : null,
    );
  }
}

class DonationBookRequestDto {
  final String? userId;
  final String? isbn;
  final String title;
  final String author;
  final String? publisher;
  final String? edition;
  final String? language;
  final String? category;
  final String? description;
  final String? bookCondition;
  final int? publicationYear;
  final int quantity;
  final String? donationType;
  final String? donationReason;
  final String? donorName;
  final String? donorEmail;
  final String? donorMobile;
  final String? addressLine1;
  final String? addressLine2;
  final String? city;
  final String? state;
  final String? postalCode;
  final String? country;
  final String? images;

  const DonationBookRequestDto({
    this.userId,
    this.isbn,
    required this.title,
    required this.author,
    this.publisher,
    this.edition,
    this.language,
    this.category,
    this.description,
    this.bookCondition,
    this.publicationYear,
    this.quantity = 1,
    this.donationType,
    this.donationReason,
    this.donorName,
    this.donorEmail,
    this.donorMobile,
    this.addressLine1,
    this.addressLine2,
    this.city,
    this.state,
    this.postalCode,
    this.country,
    this.images,
  });

  Map<String, dynamic> toJson() => {
    if (userId != null) 'userId': userId,
    if (isbn != null) 'isbn': isbn,
    'title': title,
    'author': author,
    if (publisher != null) 'publisher': publisher,
    if (edition != null) 'edition': edition,
    if (language != null) 'language': language,
    if (category != null) 'category': category,
    if (description != null) 'description': description,
    if (bookCondition != null) 'bookCondition': bookCondition,
    if (publicationYear != null) 'publicationYear': publicationYear,
    'quantity': quantity,
    if (donationType != null) 'donationType': donationType,
    if (donationReason != null) 'donationReason': donationReason,
    if (donorName != null) 'donorName': donorName,
    if (donorEmail != null) 'donorEmail': donorEmail,
    if (donorMobile != null) 'donorMobile': donorMobile,
    if (addressLine1 != null) 'addressLine1': addressLine1,
    if (addressLine2 != null) 'addressLine2': addressLine2,
    if (city != null) 'city': city,
    if (state != null) 'state': state,
    if (postalCode != null) 'postalCode': postalCode,
    if (country != null) 'country': country,
    if (images != null) 'images': images,
  };
}

// ============================================================================
// My Books: User Listed Books & User Order Items
// ============================================================================

class UserListedBookDto {
  final int listingId;
  final int? bookId;
  final String title;
  final String author;
  final String coverImage;
  final double price;
  final double rentPerDay;
  final int listingTypeId;
  final String? listingTypeName;
  final String? condition;
  final int stockQuantity;
  final String? status;
  final int? approvalStatus;
  final String? approvalStatusName;
  final String? rejectionReason;
  final double totalEarned;
  final String? location;
  final double? latitude;
  final double? longitude;
  final bool isOnlineAvailable;
  final bool isPhysicalAvailable;

  const UserListedBookDto({
    required this.listingId,
    this.bookId,
    required this.title,
    this.author = '',
    required this.coverImage,
    required this.price,
    required this.rentPerDay,
    required this.listingTypeId,
    this.listingTypeName,
    this.condition,
    required this.stockQuantity,
    this.status,
    this.approvalStatus,
    this.approvalStatusName,
    this.rejectionReason,
    this.totalEarned = 0.0,
    this.location,
    this.latitude,
    this.longitude,
    this.isOnlineAvailable = true,
    this.isPhysicalAvailable = true,
  });

  factory UserListedBookDto.fromJson(Map<String, dynamic> json) {
    final rawCover = _readOptionalString(
      json,
      const ['coverImage', 'CoverImage', 'coverImageUrl', 'imageUrl'],
    );
    final rawPrice = _readOptionalDouble(json, const ['price', 'Price']) ?? 0.0;
    final rawRent =
        _readOptionalDouble(json, const ['rentPerDay', 'RentPerDay', 'rentPrice']) ??
            0.0;
    final rawTypeId = _readOptionalInt(
      json,
      const ['listingTypeId', 'ListingTypeId', 'listingType', 'ListingType'],
    );
    final rawTypeName = _readOptionalString(
      json,
      const ['listingTypeName', 'ListingTypeName'],
    );

    return UserListedBookDto(
      listingId: _readOptionalInt(json, const ['listingId', 'ListingId', 'id']) ?? 0,
      bookId: _readOptionalInt(json, const ['bookId', 'BookId']),
      title: _readOptionalString(json, const ['title', 'Title', 'bookTitle']) ?? '',
      author: _readOptionalString(json, const ['author', 'Author', 'authorName']) ?? '',
      coverImage: ApiEndpoints.resolveMediaUrl(rawCover),
      price: rawPrice,
      rentPerDay: rawRent,
      listingTypeId: _resolveTypeId(rawTypeId, rawTypeName, rawPrice, rawRent),
      listingTypeName: rawTypeName,
      condition: _readOptionalString(json, const ['condition', 'Condition']),
      stockQuantity:
          _readOptionalInt(json, const ['stockQuantity', 'StockQuantity', 'stock']) ??
              0,
      status: _readOptionalString(json, const ['status', 'Status', 'listingStatus']),
      approvalStatus:
          _readOptionalInt(json, const ['approvalStatus', 'ApprovalStatus']),
      approvalStatusName: _readOptionalString(
        json,
        const ['approvalStatusName', 'ApprovalStatusName'],
      ),
      rejectionReason: _readOptionalString(
        json,
        const ['rejectionReason', 'RejectionReason'],
      ),
      totalEarned: _readOptionalDouble(
            json,
            const ['totalEarned', 'earned', 'earnings', 'revenue', 'totalRevenue'],
          ) ??
          0.0,
      location: _readOptionalString(
        json,
        const ['location', 'city', 'address', 'pickupLocation'],
      ),
      latitude: _readOptionalDouble(json, const ['latitude', 'Latitude', 'lat']),
      longitude: _readOptionalDouble(json, const ['longitude', 'Longitude', 'lon']),
      isOnlineAvailable: json['isOnlineAvailable'] as bool? ?? true,
      isPhysicalAvailable: json['isPhysicalAvailable'] as bool? ?? true,
    );
  }

  static int _resolveTypeId(
    int? rawId,
    String? rawName,
    double price,
    double rentPerDay,
  ) {
    if (rawId != null && rawId >= 1 && rawId <= 3) return rawId;
    final lower = rawName?.trim().toLowerCase() ?? '';
    final hasSale = lower.contains('sale') || lower.contains('buy');
    final hasRent = lower.contains('rent');
    if (hasSale && hasRent) return 3;
    if (hasRent) return 2;
    if (hasSale) return 1;
    if (price > 0 && rentPerDay > 0) return 3;
    if (rentPerDay > 0) return 2;
    return 1;
  }
}

class MyBooksOrderItemDto {
  final String orderNo;
  final int listingId;
  final int? bookId;
  final String title;
  final String author;
  final String coverImage;
  final double amount;
  final double? rentPerDay;
  final int? rentDays;
  final String? status;
  final String? paymentStatus;
  final String? transactionType;
  final DateTime? orderDate;
  final DateTime? dueDate;
  final DateTime? deliveredDate;
  final DateTime? returnedDate;

  const MyBooksOrderItemDto({
    required this.orderNo,
    required this.listingId,
    this.bookId,
    required this.title,
    this.author = '',
    required this.coverImage,
    required this.amount,
    this.rentPerDay,
    this.rentDays,
    this.status,
    this.paymentStatus,
    this.transactionType,
    this.orderDate,
    this.dueDate,
    this.deliveredDate,
    this.returnedDate,
  });

  MyBooksOrderItemDto copyWith({
    int? bookId,
    String? title,
    String? author,
    String? coverImage,
    String? status,
    DateTime? dueDate,
    DateTime? deliveredDate,
    DateTime? returnedDate,
  }) {
    return MyBooksOrderItemDto(
      orderNo: orderNo,
      listingId: listingId,
      bookId: bookId ?? this.bookId,
      title: title ?? this.title,
      author: author ?? this.author,
      coverImage: coverImage ?? this.coverImage,
      amount: amount,
      rentPerDay: rentPerDay,
      rentDays: rentDays,
      status: status ?? this.status,
      paymentStatus: paymentStatus,
      transactionType: transactionType,
      orderDate: orderDate,
      dueDate: dueDate ?? this.dueDate,
      deliveredDate: deliveredDate ?? this.deliveredDate,
      returnedDate: returnedDate ?? this.returnedDate,
    );
  }

  bool get isCancelledOrFailed {
    final s = status?.toLowerCase().trim() ?? '';
    final p = paymentStatus?.toLowerCase().trim() ?? '';
    if (s.contains('cancel') ||
        s.contains('refund') ||
        s.contains('fail') ||
        s.contains('reject') ||
        s.contains('expir')) {
      return true;
    }
    if (p == 'failed' || p == 'cancelled' || p == 'refunded') {
      return true;
    }
    // Online checkouts still waiting on payment have not completed checkout.
    if (s.contains('pending payment')) return true;
    return false;
  }

  bool get isClosed {
    if (isCancelledOrFailed) return true;
    if (returnedDate != null) return true;
    final s = status?.toLowerCase().trim() ?? '';
    return s.contains('return') || s.contains('complete');
  }

  bool get isRental {
    final tx = transactionType?.toLowerCase().trim() ?? '';
    if (tx.contains('rent')) return true;
    if (tx.contains('sale') || tx.contains('buy') || tx.contains('purchase')) {
      return false;
    }
    if ((rentDays ?? 0) > 0 || (rentPerDay ?? 0) > 0) return true;
    final s = status?.toLowerCase().trim() ?? '';
    return s.contains('rent');
  }

  bool get isOngoingRental => isRental && !isClosed;

  bool get isPurchase => !isRental && !isCancelledOrFailed;

  static List<MyBooksOrderItemDto> listFromOrderJson(
    Map<String, dynamic> orderJson,
  ) {
    final orderNo = _readOptionalString(
          orderJson,
          const ['orderNo', 'orderNumber', 'id', 'orderId'],
        ) ??
        'ORD';
    final parentStatus = _readOptionalString(
      orderJson,
      const ['orderStatus', 'status', 'paymentStatus'],
    );
    final parentPaymentStatus = _readOptionalString(
      orderJson,
      const ['paymentStatus'],
    );
    final rawOrderDate = _readOptionalString(
      orderJson,
      const ['createdDate', 'orderDate', 'createdAt', 'date'],
    );
    final parentOrderDate =
        rawOrderDate != null ? DateTime.tryParse(rawOrderDate) : null;
    final parentAmount = _readOptionalDouble(
      orderJson,
      const ['grandTotal', 'totalAmount', 'amount', 'price', 'subTotal'],
    );

    final nested = orderJson['items'] ??
        orderJson['orderItems'] ??
        orderJson['books'] ??
        orderJson['OrderItems'];

    if (nested is List) {
      final results = <MyBooksOrderItemDto>[];
      for (final rawItem in nested) {
        if (rawItem is! Map<String, dynamic>) continue;
        final item = _fromMap(
          rawItem,
          orderNo: orderNo,
          fallbackStatus: parentStatus,
          fallbackPaymentStatus: parentPaymentStatus,
          fallbackOrderDate: parentOrderDate,
          fallbackAmount: parentAmount,
        );
        if (item.title.isNotEmpty || item.listingId > 0) {
          results.add(item);
        }
      }
      if (results.isNotEmpty) return results;
    }

    final single = _fromMap(
      orderJson,
      orderNo: orderNo,
      fallbackStatus: parentStatus,
      fallbackPaymentStatus: parentPaymentStatus,
      fallbackOrderDate: parentOrderDate,
      fallbackAmount: parentAmount,
    );
    if (single.title.isNotEmpty) {
      return [single];
    }
    return const [];
  }

  static MyBooksOrderItemDto _fromMap(
    Map<String, dynamic> json, {
    required String orderNo,
    String? fallbackStatus,
    String? fallbackPaymentStatus,
    DateTime? fallbackOrderDate,
    double? fallbackAmount,
  }) {
    final rawCover = _readOptionalString(
      json,
      const ['coverImage', 'imageUrl', 'bookImage', 'coverImageUrl'],
    );
    final rawOrderDate = _readOptionalString(
      json,
      const ['createdDate', 'orderDate', 'createdAt', 'startDate', 'date'],
    );
    final rawDueDate = _readOptionalString(
      json,
      const ['dueDate', 'returnDate', 'endDate', 'expectedReturnDate'],
    );
    final txId = _readOptionalInt(json, const ['transactionTypeId']);
    final txName = _readOptionalString(
          json,
          const ['transactionTypeName', 'listingTypeName', 'orderType'],
        ) ??
        (txId == 2
            ? 'Rent'
            : (txId == 1 ? 'Sale' : null));

    return MyBooksOrderItemDto(
      orderNo: orderNo,
      listingId:
          _readOptionalInt(json, const ['listingId', 'bookListingId', 'bookId', 'id']) ??
              0,
      bookId: _readOptionalInt(json, const ['bookId', 'BookId']),
      title: _readOptionalString(json, const ['title', 'bookTitle', 'name']) ?? '',
      author: _readOptionalString(json, const ['author', 'authorName']) ?? '',
      coverImage: ApiEndpoints.resolveMediaUrl(rawCover),
      amount: _readOptionalDouble(
            json,
            const [
              'subtotal',
              'totalAmount',
              'grandTotal',
              'salePrice',
              'price',
              'amount',
            ],
          ) ??
          fallbackAmount ??
          0.0,
      rentPerDay: _readOptionalDouble(json, const ['rentPerDay', 'rentPrice']),
      rentDays: _readOptionalInt(json, const ['rentDays', 'durationDays']),
      status: _readOptionalString(json, const ['status', 'itemStatus']) ?? fallbackStatus,
      paymentStatus:
          _readOptionalString(json, const ['paymentStatus']) ?? fallbackPaymentStatus,
      transactionType: txName,
      orderDate: rawOrderDate != null
          ? (DateTime.tryParse(rawOrderDate) ?? fallbackOrderDate)
          : fallbackOrderDate,
      dueDate: rawDueDate != null ? DateTime.tryParse(rawDueDate) : null,
    );
  }
}
