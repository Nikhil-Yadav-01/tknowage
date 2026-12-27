import 'package:dio/dio.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/app_formatters.dart';
import '../../../../core/utils/rental_progress_calculator.dart';
import '../../../../core/utils/uploaded_media_parser.dart';
import '../../../address/data/dto/address_dtos.dart';
import '../../../home/data/dto/home_dtos.dart';
import '../../domain/models/active_book.dart';
import '../../domain/models/history_book.dart';
import '../../domain/models/listed_book.dart';
import '../../domain/models/listing_form_data.dart';
import '../../domain/models/my_books_feed_data.dart';
import '../../domain/models/purchased_book.dart';
import '../../domain/models/wishlist_book.dart';
import '../../domain/repositories/my_books_repository.dart';
import '../dto/book_dtos.dart';
import '../helpers/cart_stock_guard.dart';
import '../helpers/listing_metadata_enricher.dart';
import '../helpers/rent_request_order_helper.dart';

/// Live HTTP implementation of [MyBooksRepository] backed by
/// `https://api.tknowage.in`.
///
/// Never falls back to mock data: network/server failures propagate [AppFailure].
class HttpMyBooksRepository implements MyBooksRepository {
  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  final ApiClient _apiClient;
  final bool Function()? _readIsGuestSession;
  final Future<LocationFetchResult?> Function()? _readSilentLocation;

  Map<String, int>? _cachedCategoryNameToId;

  HttpMyBooksRepository(
    this._apiClient, {
    bool Function()? isGuestSession,
    Future<LocationFetchResult?> Function()? silentLocationReader,
  })  : _readIsGuestSession = isGuestSession,
        _readSilentLocation = silentLocationReader;

  bool get _hasAuthenticatedUser =>
      !(_readIsGuestSession?.call() ?? false) &&
      (_apiClient.authToken?.trim().isNotEmpty ?? false);

  @override
  Future<MyBooksFeedData> getMyBooksFeed() async {
    if (!_hasAuthenticatedUser) {
      return const MyBooksFeedData(
        activeBooks: [],
        listedBooks: [],
        purchasedBooks: [],
        historyBooks: [],
        wishlistBooks: [],
      );
    }

    final ordersFuture = _fetchOrderItems();
    final rentTrackingFuture =
        RentRequestOrderHelper(_apiClient).fetchByOrderNoOptional();
    final listedFuture = _fetchListedDtos();
    final earningsFuture = _fetchEarningsByListingId();
    final wishlistFuture = _fetchWishlistDtos();

    final rawOrderItems = await ordersFuture;
    final rentTrackingByOrderNo = await rentTrackingFuture;
    final listedDtos = await listedFuture;
    final earningsByListingId = await earningsFuture;
    final rawWishlistDtos = await wishlistFuture;

    final mergedOrderItems = _mergeRentTracking(
      rawOrderItems,
      rentTrackingByOrderNo,
    );

    final idsNeedingMeta = <int>{};
    for (final item in mergedOrderItems) {
      if (!item.isCancelledOrFailed &&
          item.listingId > 0 &&
          (item.title.trim().isEmpty || item.coverImage.trim().isEmpty)) {
        idsNeedingMeta.add(item.listingId);
      }
    }
    for (final w in rawWishlistDtos) {
      final targetId = w.listingId ?? w.bookId ?? 0;
      if (targetId > 0 &&
          ((w.price ?? 0) <= 0 && (w.rentPerDay ?? 0) <= 0 ||
              (w.title?.trim().isEmpty ?? true) ||
              (w.coverImage?.trim().isEmpty ?? true))) {
        idsNeedingMeta.add(targetId);
      }
    }

    final metadataByListingId = idsNeedingMeta.isNotEmpty
        ? await ListingMetadataEnricher(_apiClient)
            .fetchByListingIds(idsNeedingMeta)
        : const <int, BookListingMetadata>{};

    final orderItems = _enrichOrderItems(mergedOrderItems, metadataByListingId);
    final wishlistDtos =
        _enrichWishlistItems(rawWishlistDtos, metadataByListingId);

    final activeBooks = <ActiveBook>[];
    final purchasedBooks = <PurchasedBook>[];
    final historyBooks = <HistoryBook>[];

    for (final item in orderItems) {
      if (item.isOngoingRental) {
        activeBooks.add(_mapToActiveBook(item));
      } else if (item.isPurchase) {
        purchasedBooks.add(_mapToPurchasedBook(item));
      }

      if (!item.isCancelledOrFailed) {
        historyBooks.add(_mapToHistoryBook(item));
      }
    }

    final listedBooks = listedDtos
        .map((dto) => _mapToListedBook(dto, earningsByListingId))
        .toList();

    final wishlistBooks = wishlistDtos.map(_mapToWishlistBook).toList();

    return MyBooksFeedData(
      activeBooks: activeBooks,
      listedBooks: listedBooks,
      purchasedBooks: purchasedBooks,
      historyBooks: historyBooks,
      wishlistBooks: wishlistBooks,
    );
  }

  @override
  Future<List<ActiveBook>> getActiveBooks() async {
    final feed = await getMyBooksFeed();
    return feed.activeBooks;
  }

  @override
  Future<List<ListedBook>> getListedBooks() async {
    final feed = await getMyBooksFeed();
    return feed.listedBooks;
  }

  @override
  Future<List<PurchasedBook>> getPurchasedBooks() async {
    final feed = await getMyBooksFeed();
    return feed.purchasedBooks;
  }

  @override
  Future<List<HistoryBook>> getHistoryBooks() async {
    final feed = await getMyBooksFeed();
    return feed.historyBooks;
  }

  @override
  Future<List<WishlistBook>> getWishlistBooks() async {
    final feed = await getMyBooksFeed();
    return feed.wishlistBooks;
  }

  @override
  Future<void> removeFromWishlist(WishlistBook book) async {
    _requireAuth();
    final int? targetBookId = book.bookId ?? book.listingId;
    if (targetBookId == null || targetBookId <= 0) {
      throw const ValidationFailure('Unable to identify book in wishlist.');
    }

    final result = await _apiClient.delete<void>(
      endpoint: ApiEndpoints.wishlistRemove,
      queryParameters: {'bookId': targetBookId},
      parser: (_) {},
    );

    result.fold(
      onSuccess: (_) {},
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  @override
  Future<void> moveWishlistToCart(WishlistBook book) async {
    _requireAuth();
    final int? targetListingId = book.listingId ?? book.bookId;
    if (targetListingId == null || targetListingId <= 0) {
      throw const ValidationFailure('Book listing ID is unavailable.');
    }

    final bool isRental =
        book.listingTypeId == 2 ||
        (book.listingTypeId != 1 && (book.numericRentPrice ?? 0) > 0);

    final shouldAdd = await CartStockGuard(_apiClient).prepareAddToCart(
      listingId: targetListingId,
      isRental: isRental,
      additionalQuantity: 1,
      skipIfAlreadyInCart: true,
    );
    if (!shouldAdd) return;

    final result = await _apiClient.post<void>(
      endpoint: ApiEndpoints.cartAdd,
      queryParameters: {
        'listingId': targetListingId,
        'quantity': 1,
        'transactionTypeId': isRental ? 2 : 1,
        'rentDays': isRental ? 7 : 0,
      },
      parser: (_) {},
    );

    result.fold(
      onSuccess: (_) {},
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  static const int _maxUploadImageBytes = 5 * 1024 * 1024;
  static const Set<String> _allowedImageExtensions = {
    'jpg',
    'jpeg',
    'png',
    'webp',
  };

  @override
  Future<void> removeListing(ListedBook book) async {
    _requireAuth();
    final int? listingId = book.listingId;
    if (listingId == null || listingId <= 0) {
      throw const ValidationFailure('Listing ID is unavailable.');
    }

    final draft = await getListingForEdit(book);
    final updateDto = UpdateListingRequestDto(
      price: draft.price,
      rentPerDay: draft.rentPerDay,
      listingTypeId: draft.listingTypeId,
      condition: draft.condition,
      isOnlineAvailable: draft.isOnlineAvailable,
      isPhysicalAvailable: draft.isPhysicalAvailable,
      latitude: draft.latitude,
      longitude: draft.longitude,
      stock: 0,
      coverImage: draft.coverImage,
      images: draft.images,
      description: draft.description,
    );

    final result = await _apiClient.put<void>(
      endpoint: ApiEndpoints.updateListing(listingId),
      data: updateDto.toJson(),
      parser: (_) {},
    );

    result.fold(
      onSuccess: (_) {},
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  @override
  Future<void> updateListing(
    ListedBook book,
    UpdateListingRequestDto request,
  ) async {
    _requireAuth();
    final int? listingId = book.listingId;
    if (listingId == null || listingId <= 0) {
      throw const ValidationFailure('Missing listing ID for this book.');
    }

    final result = await _apiClient.put<void>(
      endpoint: ApiEndpoints.updateListing(listingId),
      data: request.toJson(),
      parser: (_) {},
    );

    result.fold(
      onSuccess: (_) {},
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  @override
  Future<void> addListing(AddBookRequestDto request) async {
    _requireAuth();

    int? resolvedCategoryId = request.categoryId;
    if (resolvedCategoryId == null &&
        request.categoryName != null &&
        request.categoryName!.trim().isNotEmpty) {
      resolvedCategoryId = await _resolveCategoryId(request.categoryName!);
    }

    double lat = request.latitude;
    double lon = request.longitude;
    if (lat == 0.0 && lon == 0.0) {
      final coords = await _resolveUserCoordinates();
      if (coords != null) {
        lat = coords.$1;
        lon = coords.$2;
      }
    }

    final payload = request.copyWith(
      categoryId: resolvedCategoryId,
      latitude: lat,
      longitude: lon,
    );

    final result = await _apiClient.post<void>(
      endpoint: ApiEndpoints.addBook,
      data: payload.toJson(),
      parser: (_) {},
    );

    result.fold(
      onSuccess: (_) {},
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  @override
  Future<List<String>> getBookCategories() async {
    final categories = await getCategories();
    return categories.map((c) => c.name).toList();
  }

  @override
  Future<List<BookCategoryOption>> getCategories() async {
    final categories = await _fetchCategories();
    return categories
        .where((c) => c.id > 0 && c.categoryName.trim().isNotEmpty)
        .map(
          (c) => BookCategoryOption(
            id: c.id,
            name: c.categoryName.trim(),
          ),
        )
        .toList();
  }

  @override
  Future<List<ListingTypeOption>> getListingTypes() async {
    final result = await _apiClient.get<List<ListingTypeDto>>(
      endpoint: ApiEndpoints.listingTypes,
      parser: (data) => _extractList(
        data,
        keys: const ['listingTypes', 'items', 'data'],
      ).map(ListingTypeDto.fromJson).toList(),
    );

    final items = result.fold(
      onSuccess: (list) => list,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );

    return items
        .where(
          (t) => t.listingTypeId > 0 && t.listingTypeName.trim().isNotEmpty,
        )
        .map(
          (t) => ListingTypeOption(
            id: t.listingTypeId,
            name: t.listingTypeName.trim(),
            description: t.description?.trim() ?? '',
          ),
        )
        .toList();
  }

  @override
  Future<ListingEditDraft> getListingForEdit(ListedBook book) async {
    _requireAuth();
    final int? listingId = book.listingId;
    if (listingId == null || listingId <= 0) {
      throw const ValidationFailure('Missing listing ID for this book.');
    }

    final result = await _apiClient.get<BookDetailsResponseDto>(
      endpoint: ApiEndpoints.bookDetails(listingId),
      parser: (data) => data is Map<String, dynamic>
          ? BookDetailsResponseDto.fromJson(data)
          : const BookDetailsResponseDto(
              book: BookDetailDto(
                bookId: 0,
                title: '',
                author: '',
                listingId: 0,
                price: 0,
                rentPerDay: 0,
              ),
              images: [],
            ),
    );

    final response = result.fold(
      onSuccess: (dto) => dto,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );

    final detail = response.book;
    final resolvedCover =
        UploadedMediaParser.toRelativeMediaPath(detail.coverImage) ??
            UploadedMediaParser.toRelativeMediaPath(book.imageUrl);
    final gallery = response.images
        .map((img) => UploadedMediaParser.toRelativeMediaPath(img.imageUrl))
        .whereType<String>()
        .where((url) => url.isNotEmpty)
        .toList();

    final rawTypeId = detail.listingTypeId ?? book.listingTypeId;
    final int resolvedTypeId;
    if (rawTypeId != null && rawTypeId >= 1 && rawTypeId <= 4) {
      resolvedTypeId = rawTypeId;
    } else if (detail.rentPerDay > 0 && detail.price > 0) {
      resolvedTypeId = 3;
    } else if (detail.rentPerDay > 0) {
      resolvedTypeId = 2;
    } else {
      resolvedTypeId = 1;
    }

    return ListingEditDraft(
      listingId: listingId,
      title: detail.title.trim().isNotEmpty ? detail.title.trim() : book.title,
      author: detail.author.trim(),
      status: book.status,
      rejectionReason: book.rejectionReason,
      price: detail.price,
      rentPerDay: detail.rentPerDay > 0 ? detail.rentPerDay : null,
      listingTypeId: resolvedTypeId,
      condition: detail.condition ?? book.condition,
      isOnlineAvailable: detail.isOnlineAvailable,
      isPhysicalAvailable: detail.isPhysicalAvailable,
      latitude: detail.latitude ?? book.latitude ?? 0.0,
      longitude: detail.longitude ?? book.longitude ?? 0.0,
      stock: detail.stockQuantity,
      coverImage: (resolvedCover != null && resolvedCover.isNotEmpty)
          ? resolvedCover
          : null,
      images: gallery,
      description: detail.description,
    );
  }

  @override
  Future<List<String>> uploadBookImages(
    List<ListingImageUpload> uploads,
  ) async {
    _requireAuth();
    if (uploads.isEmpty) return const [];

    final files = <MultipartFile>[];
    for (final upload in uploads) {
      _validateImageUpload(upload);
      final safeName = upload.fileName.trim().isEmpty
          ? 'book_image.jpg'
          : upload.fileName.trim();
      files.add(MultipartFile.fromBytes(upload.bytes, filename: safeName));
    }

    final formData = FormData.fromMap({'files': files});
    final uploadRes = await _apiClient.postMultipart<List<String>>(
      endpoint: ApiEndpoints.uploadImages,
      formData: formData,
      parser: UploadedMediaParser.extractImageUrls,
    );

    final urls = uploadRes.fold(
      onSuccess: (list) => list,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
    if (urls.isEmpty) {
      throw const ServerFailure(
        'Server did not return uploaded image URLs. Please try again.',
      );
    }
    return urls;
  }

  void _validateImageUpload(ListingImageUpload upload) {
    if (upload.bytes.isEmpty) {
      throw const ValidationFailure('Selected image file is empty.');
    }
    if (upload.bytes.length > _maxUploadImageBytes) {
      throw const ValidationFailure(
        'Each image must be 5 MB or smaller.',
      );
    }
    final cleanName = upload.fileName.trim();
    final dotIdx = cleanName.lastIndexOf('.');
    if (dotIdx >= 0 && dotIdx < cleanName.length - 1) {
      final ext = cleanName.substring(dotIdx + 1).toLowerCase();
      if (!_allowedImageExtensions.contains(ext)) {
        throw const ValidationFailure(
          'Unsupported image format. Please choose JPG, PNG, or WEBP.',
        );
      }
    }
  }

  void _requireAuth() {
    if (!_hasAuthenticatedUser) {
      throw const ServerFailure(
        'Please log in to manage your books.',
        401,
      );
    }
  }

  Future<List<MyBooksOrderItemDto>> _fetchOrderItems() async {
    final result = await _apiClient.get<List<Map<String, dynamic>>>(
      endpoint: ApiEndpoints.userOrders,
      parser: (data) => _extractList(
        data,
        keys: const ['orders', 'items', 'data'],
      ),
    );

    final orders = result.fold(
      onSuccess: (items) => items,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );

    final parsed = <MyBooksOrderItemDto>[];
    for (final orderJson in orders) {
      parsed.addAll(MyBooksOrderItemDto.listFromOrderJson(orderJson));
    }
    return parsed;
  }

  Future<List<UserListedBookDto>> _fetchListedDtos() async {
    final result = await _apiClient.get<List<UserListedBookDto>>(
      endpoint: ApiEndpoints.userListedBooks,
      parser: (data) => _extractList(
        data,
        keys: const ['books', 'listings', 'items', 'data'],
      )
          .map(UserListedBookDto.fromJson)
          .where((item) => item.title.isNotEmpty)
          .toList(),
    );

    return result.fold(
      onSuccess: (items) => items,
      onFailure: (message, ex) {
        // Reader accounts may receive 403 on seller-only listed books endpoint.
        if (ex is ApiException && ex.statusCode == 403) {
          return const <UserListedBookDto>[];
        }
        throw AppFailure.fromResult(message, ex);
      },
    );
  }

  Future<Map<int, double>> _fetchEarningsByListingId() async {
    final result = await _apiClient.get<List<Map<String, dynamic>>>(
      endpoint: ApiEndpoints.sellerTransactions,
      parser: (data) => _extractList(
        data,
        keys: const ['transactions', 'items', 'records', 'data'],
      ),
    );

    return result.fold(
      onSuccess: (rows) {
        final totals = <int, double>{};
        for (final row in rows) {
          final rawListingId = row['ListingId'] ?? row['listingId'];
          final rawAmount = row['TotalAmount'] ?? row['totalAmount'];
          final listingId = rawListingId is num
              ? rawListingId.toInt()
              : int.tryParse(rawListingId?.toString() ?? '') ?? 0;
          final amount = rawAmount is num
              ? rawAmount.toDouble()
              : double.tryParse(rawAmount?.toString() ?? '') ?? 0.0;
          if (listingId > 0 && amount != 0.0) {
            totals[listingId] = (totals[listingId] ?? 0.0) + amount;
          }
        }
        return totals;
      },
      // SellerReport endpoints return 403 for Reader accounts and are optional
      // enrichment for Listed cards; never break My Books if unavailable.
      onFailure: (_, _) => const <int, double>{},
    );
  }

  Future<List<WishlistItemDto>> _fetchWishlistDtos() async {
    final result = await _apiClient.get<List<WishlistItemDto>>(
      endpoint: ApiEndpoints.wishlistGet,
      parser: (data) => _extractList(
        data,
        keys: const ['wishlist', 'items', 'books', 'data'],
      ).map(WishlistItemDto.fromJson).toList(),
    );

    return result.fold(
      onSuccess: (items) => items,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  Future<List<CategoryDto>> _fetchCategories() async {
    final result = await _apiClient.get<List<CategoryDto>>(
      endpoint: ApiEndpoints.categories,
      parser: (data) => _extractList(
        data,
        keys: const ['categories', 'items', 'data'],
      ).map(CategoryDto.fromJson).toList(),
    );

    final categories = result.fold(
      onSuccess: (items) => items,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );

    if (categories.isNotEmpty) {
      _cachedCategoryNameToId = {
        for (final cat in categories)
          if (cat.id > 0 && cat.categoryName.trim().isNotEmpty)
            cat.categoryName.trim().toLowerCase(): cat.id,
      };
    }
    return categories;
  }

  Future<int?> _resolveCategoryId(String categoryName) async {
    if (_cachedCategoryNameToId == null || _cachedCategoryNameToId!.isEmpty) {
      try {
        await _fetchCategories();
      } catch (_) {}
    }

    final map = _cachedCategoryNameToId;
    if (map == null || map.isEmpty) return null;

    final lower = categoryName.trim().toLowerCase();
    if (map.containsKey(lower)) return map[lower];

    for (final entry in map.entries) {
      if (entry.key.contains(lower) || lower.contains(entry.key)) {
        return entry.value;
      }
    }
    return null;
  }

  Future<(double, double)?> _resolveUserCoordinates() async {
    try {
      final addrRes = await _apiClient.get<List<AddressDto>>(
        endpoint: ApiEndpoints.addressGet,
        parser: (data) => _extractList(
          data,
          keys: const ['addresses', 'items', 'data'],
        ).map(AddressDto.fromJson).toList(),
      );
      final addresses = addrRes.fold(
        onSuccess: (list) => list,
        onFailure: (_, _) => const <AddressDto>[],
      );
      for (final addr in addresses) {
        if (addr.isDefault &&
            _isValidCoord(addr.latitude, addr.longitude)) {
          return (addr.latitude!, addr.longitude!);
        }
      }
      for (final addr in addresses) {
        if (_isValidCoord(addr.latitude, addr.longitude)) {
          return (addr.latitude!, addr.longitude!);
        }
      }
    } catch (_) {}

    try {
      final profileRes = await _apiClient.get<UserProfileLocationDto?>(
        endpoint: ApiEndpoints.profile,
        parser: (data) => data is Map<String, dynamic>
            ? UserProfileLocationDto.fromJson(data)
            : null,
      );
      final profile = profileRes.fold(
        onSuccess: (v) => v,
        onFailure: (_, _) => null,
      );
      if (profile != null &&
          _isValidCoord(profile.latitude, profile.longitude)) {
        return (profile.latitude!, profile.longitude!);
      }
    } catch (_) {}

    if (_readSilentLocation != null) {
      try {
        final gps = await _readSilentLocation();
        if (gps != null &&
            gps.isSuccess &&
            _isValidCoord(gps.latitude, gps.longitude)) {
          return (gps.latitude!, gps.longitude!);
        }
      } catch (_) {}
    }
    return null;
  }

  bool _isValidCoord(double? lat, double? lon) {
    if (lat == null || lon == null) return false;
    if (lat == 0 && lon == 0) return false;
    return lat >= -90 && lat <= 90 && lon >= -180 && lon <= 180;
  }

  List<MyBooksOrderItemDto> _mergeRentTracking(
    List<MyBooksOrderItemDto> items,
    Map<String, RentRequestOrderTracking> trackingByOrderNo,
  ) {
    if (trackingByOrderNo.isEmpty) return items;
    return items.map((item) {
      if (!item.isRental) return item;
      final track = trackingByOrderNo[item.orderNo.trim().toLowerCase()];
      if (track == null) return item;

      final mergedStatus = track.readableStatus ?? item.status;
      final effectiveDue = item.dueDate ??
          (track.deliveredDate != null && (item.rentDays ?? 0) > 0
              ? track.deliveredDate!.add(Duration(days: item.rentDays!))
              : null);

      return item.copyWith(
        status: track.isCancelledOrClosed
            ? (mergedStatus ?? 'Cancelled')
            : mergedStatus,
        dueDate: effectiveDue,
        deliveredDate: track.deliveredDate,
        returnedDate: track.returnedDate,
      );
    }).toList();
  }

  List<MyBooksOrderItemDto> _enrichOrderItems(
    List<MyBooksOrderItemDto> items,
    Map<int, BookListingMetadata> metadataByListingId,
  ) {
    if (metadataByListingId.isEmpty) return items;
    return items.map((item) {
      final meta = metadataByListingId[item.listingId];
      if (meta == null) return item;
      return item.copyWith(
        bookId: item.bookId ?? meta.bookId,
        title: item.title.trim().isNotEmpty
            ? item.title
            : (meta.title ?? 'Book Listing #${item.listingId}'),
        author: item.author.trim().isNotEmpty ? item.author : (meta.author ?? ''),
        coverImage: item.coverImage.trim().isNotEmpty
            ? item.coverImage
            : (meta.coverImage ?? ''),
      );
    }).toList();
  }

  List<WishlistItemDto> _enrichWishlistItems(
    List<WishlistItemDto> items,
    Map<int, BookListingMetadata> metadataByListingId,
  ) {
    if (metadataByListingId.isEmpty) return items;
    return items.map((w) {
      final targetId = w.listingId ?? w.bookId ?? 0;
      final meta = metadataByListingId[targetId];
      if (meta == null) return w;
      return WishlistItemDto(
        bookId: w.bookId ?? meta.bookId,
        listingId: w.listingId ?? meta.listingId,
        title: (w.title?.trim().isNotEmpty ?? false) ? w.title : meta.title,
        author: (w.author?.trim().isNotEmpty ?? false) ? w.author : meta.author,
        coverImage: (w.coverImage?.trim().isNotEmpty ?? false)
            ? w.coverImage
            : meta.coverImage,
        price: (w.price ?? 0) > 0
            ? w.price
            : (meta.price > 0 ? meta.price : null),
        rentPerDay: (w.rentPerDay ?? 0) > 0
            ? w.rentPerDay
            : (meta.rentPerDay > 0 ? meta.rentPerDay : null),
        listingTypeId: w.listingTypeId,
      );
    }).toList();
  }

  ActiveBook _mapToActiveBook(MyBooksOrderItemDto item) {
    final now = DateTime.now();
    final DateTime? startAnchor = item.deliveredDate ?? item.orderDate;
    final DateTime? effectiveDue = item.dueDate ??
        (item.deliveredDate != null && (item.rentDays ?? 0) > 0
            ? item.deliveredDate!.add(Duration(days: item.rentDays!))
            : null);

    final timing = RentalProgressCalculator.compute(
      now: now,
      start: startAnchor,
      due: effectiveDue,
      status: item.status,
    );
    final String remainingText = timing.hasDueDate
        ? timing.dueInText
        : (item.status?.trim().isNotEmpty == true
            ? item.status!.trim()
            : timing.dueInText);

    return ActiveBook(
      rentalId: item.orderNo,
      listingId: item.listingId,
      title: item.title.trim().isNotEmpty
          ? item.title.trim()
          : (item.listingId > 0
              ? 'Book Listing #${item.listingId}'
              : 'Rented Book'),
      author: item.author.isNotEmpty ? item.author : 'Active Rental',
      remainingText: remainingText,
      progress: timing.progress,
      imageUrl: item.coverImage,
      urgent: timing.urgent,
    );
  }

  ListedBook _mapToListedBook(
    UserListedBookDto dto,
    Map<int, double> earningsByListingId,
  ) {
    final approvalLower = dto.approvalStatusName?.trim().toLowerCase() ?? '';
    final statusLower = dto.status?.trim().toLowerCase() ?? '';
    final ListingStatus statusType;
    final String statusLabel;

    final isRejected =
        dto.approvalStatus == 2 || approvalLower.contains('reject');
    final isPendingApproval = dto.approvalStatus == 0 ||
        approvalLower.contains('pending') ||
        statusLower.contains('pending');

    if (isRejected) {
      statusType = ListingStatus.rejected;
      statusLabel = 'Rejected';
    } else if (isPendingApproval) {
      statusType = ListingStatus.pending;
      statusLabel = 'Pending Approval';
    } else if (statusLower.contains('rent')) {
      statusType = ListingStatus.rentedOut;
      statusLabel = 'Rented out';
    } else if (dto.stockQuantity <= 0) {
      statusType = ListingStatus.rentedOut;
      statusLabel = 'Out of stock';
    } else {
      statusType = ListingStatus.available;
      statusLabel = 'Available';
    }

    final cleanReason = dto.rejectionReason?.trim();
    final locationLabel = (isRejected &&
            cleanReason != null &&
            cleanReason.isNotEmpty)
        ? 'Reason: $cleanReason'
        : ((dto.location != null && dto.location!.isNotEmpty)
            ? dto.location!
            : (dto.author.isNotEmpty ? 'By ${dto.author}' : ''));

    final resolvedEarned =
        earningsByListingId[dto.listingId] ?? dto.totalEarned;

    return ListedBook(
      listingId: dto.listingId,
      bookId: dto.bookId,
      title: dto.title,
      author: dto.author.trim().isNotEmpty ? dto.author.trim() : null,
      location: locationLabel,
      status: statusLabel,
      earned:
          '${AppFormatters.rupeeSymbol}${_formatCompactAmount(resolvedEarned)}',
      imageUrl: dto.coverImage,
      type: statusType,
      price: dto.price,
      rentPerDay: dto.rentPerDay,
      listingTypeId: dto.listingTypeId,
      listingTypeName: dto.listingTypeName,
      condition: dto.condition,
      stockQuantity: dto.stockQuantity,
      latitude: dto.latitude,
      longitude: dto.longitude,
      rejectionReason: dto.rejectionReason,
      isOnlineAvailable: dto.isOnlineAvailable,
      isPhysicalAvailable: dto.isPhysicalAvailable,
    );
  }

  PurchasedBook _mapToPurchasedBook(MyBooksOrderItemDto item) {
    final dateText = item.orderDate != null
        ? 'Purchased on ${_formatShortDate(item.orderDate!)}'
        : (item.orderNo.isNotEmpty ? 'Order #${item.orderNo}' : 'Purchased');

    return PurchasedBook(
      listingId: item.listingId > 0 ? item.listingId : null,
      bookId: item.bookId,
      title: item.title.trim().isNotEmpty
          ? item.title.trim()
          : (item.listingId > 0
              ? 'Book Listing #${item.listingId}'
              : 'Purchased Book'),
      author: item.author.trim(),
      purchasedOn: dateText,
      imageUrl: item.coverImage,
    );
  }

  HistoryBook _mapToHistoryBook(MyBooksOrderItemDto item) {
    final dt = item.orderDate;
    final monthText = dt != null
        ? '${_monthNames[dt.month - 1]} ${dt.year}'
        : 'Recent';
    final dateText = dt != null ? _formatShortDate(dt) : item.orderNo;

    return HistoryBook(
      rentalId: item.orderNo,
      listingId: item.listingId > 0 ? item.listingId : null,
      month: monthText,
      title: item.title,
      date: dateText,
      price: '${AppFormatters.rupeeSymbol}${_formatCompactAmount(item.amount)}',
      type: item.isRental ? HistoryType.rental : HistoryType.purchase,
      imageUrl: item.coverImage,
    );
  }

  WishlistBook _mapToWishlistBook(WishlistItemDto dto) {
    final double rent = dto.rentPerDay ?? 0.0;
    final double buy = dto.price ?? 0.0;
    final String priceLabel;
    if (rent > 0 && dto.listingTypeId != 1) {
      priceLabel =
          '${AppFormatters.rupeeSymbol}${_formatCompactAmount(rent)}/day';
    } else if (buy > 0) {
      priceLabel = '${AppFormatters.rupeeSymbol}${_formatCompactAmount(buy)}';
    } else {
      priceLabel = '';
    }

    return WishlistBook(
      listingId: dto.listingId,
      bookId: dto.bookId,
      title: dto.title?.trim() ?? '',
      author: dto.author?.trim() ?? '',
      rentPrice: priceLabel,
      imageUrl: dto.coverImage ?? '',
      buyPrice: buy > 0 ? buy : null,
      numericRentPrice: rent > 0 ? rent : null,
      listingTypeId: dto.listingTypeId,
    );
  }

  String _formatShortDate(DateTime dt) {
    return '${_shortMonths[dt.month - 1]} ${dt.day.toString().padLeft(2, '0')}, ${dt.year}';
  }

  String _formatCompactAmount(double amount) {
    if (amount == amount.roundToDouble()) {
      return amount.toInt().toString();
    }
    return amount.toStringAsFixed(0);
  }

  List<Map<String, dynamic>> _extractList(
    dynamic data, {
    required List<String> keys,
  }) {
    if (data is List) {
      return data.whereType<Map<String, dynamic>>().toList();
    }
    if (data is Map<String, dynamic>) {
      for (final key in keys) {
        final candidate = data[key];
        if (candidate is List) {
          return candidate.whereType<Map<String, dynamic>>().toList();
        }
      }
    }
    return const [];
  }
}
