import '../../../../core/errors/app_failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../dto/book_dtos.dart';

/// Hydrated catalog metadata for a book listing from `/api/books/details/{listingId}`.
class BookListingMetadata {
  final int listingId;
  final int? bookId;
  final String? title;
  final String? author;
  final String? coverImage;
  final double price;
  final double rentPerDay;
  final double securityMoney;
  final String? vendor;
  final String? categoryName;
  final double? latitude;
  final double? longitude;

  const BookListingMetadata({
    required this.listingId,
    this.bookId,
    this.title,
    this.author,
    this.coverImage,
    this.price = 0.0,
    this.rentPerDay = 0.0,
    this.securityMoney = 0.0,
    this.vendor,
    this.categoryName,
    this.latitude,
    this.longitude,
  });
}

/// Shared deduplicated metadata enricher backed by `GET /api/books/details/{listingId}`.
///
/// Used across My Books, Rental History, and Home Continue Reading when endpoints
/// such as `/api/Order/Order/user` or `/api/books/wishlist` omit book titles,
/// covers, authors, or prices.
class ListingMetadataEnricher {
  final ApiClient _apiClient;

  const ListingMetadataEnricher(this._apiClient);

  /// Fetches metadata in parallel for every unique positive ID in [listingIds].
  Future<Map<int, BookListingMetadata>> fetchByListingIds(
    Iterable<int> listingIds,
  ) async {
    final uniqueIds = listingIds.where((id) => id > 0).toSet();
    if (uniqueIds.isEmpty) return const <int, BookListingMetadata>{};

    final entries = await Future.wait(
      uniqueIds.map((id) async {
        final meta = await _fetchOne(id);
        return meta != null ? MapEntry(id, meta) : null;
      }),
    );

    return {
      for (final entry in entries)
        if (entry != null) entry.key: entry.value,
    };
  }

  Future<BookListingMetadata?> _fetchOne(int listingId) async {
    final result = await _apiClient.get<BookDetailsResponseDto?>(
      endpoint: ApiEndpoints.bookDetails(listingId),
      parser: (data) {
        if (data is Map<String, dynamic>) {
          return BookDetailsResponseDto.fromJson(data);
        }
        if (data is List && data.isNotEmpty) {
          return BookDetailsResponseDto.fromJson({'book': data});
        }
        return null;
      },
    );

    return result.fold(
      onSuccess: (dto) {
        if (dto == null) return null;
        final book = dto.book;
        final rawCover = book.coverImage?.trim();
        final fallbackImg = dto.images
            .map((img) => img.imageUrl.trim())
            .firstWhere((url) => url.isNotEmpty, orElse: () => '');
        final resolvedCover = ApiEndpoints.resolveMediaUrl(
          (rawCover != null && rawCover.isNotEmpty) ? rawCover : fallbackImg,
        );
        final title = book.title.trim();
        final author = book.author.trim();
        final vendor = book.vendor?.trim();
        final category = book.categoryName?.trim();
        return BookListingMetadata(
          listingId: listingId,
          bookId: book.bookId > 0 ? book.bookId : null,
          title: title.isNotEmpty ? title : null,
          author: author.isNotEmpty ? author : null,
          coverImage: resolvedCover.isNotEmpty ? resolvedCover : null,
          price: book.price,
          rentPerDay: book.rentPerDay,
          securityMoney: book.securityMoney,
          vendor: (vendor != null && vendor.isNotEmpty) ? vendor : null,
          categoryName:
              (category != null && category.isNotEmpty) ? category : null,
          latitude: book.latitude,
          longitude: book.longitude,
        );
      },
      onFailure: (message, ex) {
        final failure = AppFailure.fromResult(message, ex);
        if (failure is ServerFailure && failure.statusCode == 401) {
          throw failure;
        }
        return null;
      },
    );
  }
}
