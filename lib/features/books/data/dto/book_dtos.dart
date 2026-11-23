// Book Catalog, Listing, Cart & Wishlist DTOs
// Matches https://api.tknowage.in/api/books/*, /api/cart/*, /api/books/wishlist/*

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
    final bookData = json['book'] as Map<String, dynamic>? ?? {};
    final imagesData = json['images'] as List<dynamic>? ?? [];
    return BookDetailsResponseDto(
      book: BookDetailDto.fromJson(bookData),
      images: imagesData.map((e) => BookImageDto.fromJson(e as Map<String, dynamic>)).toList(),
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
  });

  factory BookDetailDto.fromJson(Map<String, dynamic> json) {
    return BookDetailDto(
      bookId: json['bookId'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      author: json['author'] as String? ?? '',
      publisher: json['publisher'] as String?,
      language: json['language'] as String?,
      edition: json['edition'] as String?,
      coverImage: json['coverImage'] as String?,
      description: json['description'] as String?,
      listingId: json['listingId'] as int? ?? 0,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      rentPerDay: (json['rentPerDay'] as num?)?.toDouble() ?? 0.0,
      listingTypeId: json['listingTypeId'] as int?,
      listingTypeName: json['listingTypeName'] as String?,
      condition: json['condition'] as String?,
      isOnlineAvailable: json['isOnlineAvailable'] as bool? ?? true,
      isPhysicalAvailable: json['isPhysicalAvailable'] as bool? ?? true,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      stockQuantity: json['stockQuantity'] as int? ?? 0,
      securityMoney: (json['securityMoney'] as num?)?.toDouble() ?? 0.0,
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
      id: json['id'] as int? ?? 0,
      listingId: json['listingId'] as int? ?? 0,
      imageUrl: json['imageUrl'] as String? ?? '',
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
  final int listingId;
  final String? title;
  final String? author;
  final String? coverImage;
  final int quantity;
  final int transactionTypeId;
  final int? rentDays;
  final double price;
  final double? subtotal;

  const CartItemDto({
    this.id,
    required this.listingId,
    this.title,
    this.author,
    this.coverImage,
    required this.quantity,
    required this.transactionTypeId,
    this.rentDays,
    required this.price,
    this.subtotal,
  });

  factory CartItemDto.fromJson(Map<String, dynamic> json) {
    return CartItemDto(
      id: json['id'] as int?,
      listingId: json['listingId'] as int? ?? 0,
      title: json['title'] as String?,
      author: json['author'] as String?,
      coverImage: json['coverImage'] as String?,
      quantity: json['quantity'] as int? ?? 1,
      transactionTypeId: json['transactionTypeId'] as int? ?? 1,
      rentDays: json['rentDays'] as int?,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      subtotal: (json['subtotal'] as num?)?.toDouble(),
    );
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

  const WishlistItemDto({
    this.id,
    this.bookId,
    this.listingId,
    this.title,
    this.author,
    this.coverImage,
    this.price,
  });

  factory WishlistItemDto.fromJson(Map<String, dynamic> json) {
    return WishlistItemDto(
      id: json['id'] as int?,
      bookId: json['bookId'] as int?,
      listingId: json['listingId'] as int?,
      title: json['title'] as String?,
      author: json['author'] as String?,
      coverImage: json['coverImage'] as String?,
      price: (json['price'] as num?)?.toDouble(),
    );
  }
}

class CouponDto {
  final String code;
  final String? title;
  final String? description;
  final String? discountType;
  final double discountValue;
  final double minOrderAmount;
  final double maxDiscount;

  const CouponDto({
    required this.code,
    this.title,
    this.description,
    this.discountType,
    required this.discountValue,
    this.minOrderAmount = 0.0,
    this.maxDiscount = 0.0,
  });

  factory CouponDto.fromJson(Map<String, dynamic> json) {
    return CouponDto(
      code: json['code'] as String? ?? '',
      title: json['title'] as String?,
      description: json['description'] as String?,
      discountType: json['discountType'] as String?,
      discountValue: (json['discountValue'] as num?)?.toDouble() ?? 0.0,
      minOrderAmount: (json['minOrderAmount'] as num?)?.toDouble() ?? 0.0,
      maxDiscount: (json['maxDiscount'] as num?)?.toDouble() ?? 0.0,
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
  final String? language;
  final String? edition;
  final String? coverImage;
  final String? description;
  final double price;
  final double? rentPerDay;
  final int listingType; // 1 = Sale, 2 = Rent, 3 = SaleAndRent
  final String? condition; // "New", "Good", "Fair"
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
  final int rating;
  final String? comment;
  final DateTime? createdAt;

  const BookReviewItemDto({
    this.id,
    required this.bookId,
    this.userName,
    required this.rating,
    this.comment,
    this.createdAt,
  });

  factory BookReviewItemDto.fromJson(Map<String, dynamic> json) {
    return BookReviewItemDto(
      id: json['id'] as int?,
      bookId: json['bookId'] as int? ?? 0,
      userName: json['userName'] as String? ?? json['name'] as String?,
      rating: json['rating'] as int? ?? 5,
      comment: json['comment'] as String?,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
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
