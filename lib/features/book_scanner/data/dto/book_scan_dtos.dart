import '../../domain/models/scanned_book_order.dart';
import '../../services/barcode_parser.dart';

/// Request DTO matching Swagger `ScanOutDto` (`POST /api/ListerScan/scan-out`).
class ScanOutRequestDto {
  final String? code;
  final int orderItemId;
  final List<String>? photos;
  final String? remarks;

  const ScanOutRequestDto({
    this.code,
    required this.orderItemId,
    this.photos,
    this.remarks,
  });

  Map<String, dynamic> toJson() => {
        if (code != null && code!.isNotEmpty) 'code': code,
        'orderItemId': orderItemId,
        if (photos != null && photos!.isNotEmpty) 'photos': photos,
        if (remarks != null && remarks!.trim().isNotEmpty)
          'remarks': remarks!.trim(),
      };
}

/// Request DTO matching Swagger `ScanInDto` (`POST /api/ListerScan/scan-in`).
class ScanInRequestDto {
  final String? code;
  final List<String>? photos;
  final String? remarks;
  final DateTime? returnedAt;

  const ScanInRequestDto({
    this.code,
    this.photos,
    this.remarks,
    this.returnedAt,
  });

  Map<String, dynamic> toJson() => {
        if (code != null && code!.isNotEmpty) 'code': code,
        if (photos != null && photos!.isNotEmpty) 'photos': photos,
        if (remarks != null && remarks!.trim().isNotEmpty)
          'remarks': remarks!.trim(),
        if (returnedAt != null) 'returnedAt': returnedAt!.toUtc().toIso8601String(),
      };
}

/// Request DTO matching Swagger `DeliveredDto`
/// (`POST /api/ListerScan/orders/{orderId}/delivered`).
class DeliveredRequestDto {
  final DateTime? deliveredOn;

  const DeliveredRequestDto({this.deliveredOn});

  Map<String, dynamic> toJson() => {
        'deliveredOn': (deliveredOn ?? DateTime.now()).toUtc().toIso8601String(),
      };
}

/// Request DTO matching Swagger `MarkReturnedDto`
/// (`POST /api/SecurityDeposit/orders/{orderId}/returned`).
class MarkReturnedRequestDto {
  final DateTime? returnedDate;
  final String? remarks;

  const MarkReturnedRequestDto({
    this.returnedDate,
    this.remarks,
  });

  Map<String, dynamic> toJson() => {
        'returnedDate': (returnedDate ?? DateTime.now()).toUtc().toIso8601String(),
        if (remarks != null && remarks!.trim().isNotEmpty)
          'remarks': remarks!.trim(),
      };
}

/// Defensive parser for `GET /api/ListerScan/scan/{code}` & `/api/BookScan/scan/{code}`
/// supporting flat or nested (`copy`, `book`, `listing`, `order`, `orderItem`) shapes.
class BookScanLookupMapper {
  BookScanLookupMapper._();

  static ScannedBookOrder fromJson(
    Map<String, dynamic> json, {
    required ParsedScanData parsed,
    String fallbackCustomerName = 'Reader',
    String fallbackContact = '',
  }) {
    final copyMap = _mapAt(json, const ['copy', 'bookCopy', 'copyDetails']);
    final orderMap = _mapAt(json, const ['order', 'activeOrder', 'orderDetails']);
    final itemMap = _mapAt(json, const ['orderItem', 'item', 'activeOrderItem']);
    final bookMap = _mapAt(json, const ['book', 'bookDetails', 'listing', 'bookListing']);
    final buyerMap = _mapAt(json, const ['buyer', 'customer', 'reader', 'user']);

    final all = <Map<String, dynamic>>[
      json,
      ?itemMap,
      ?orderMap,
      ?copyMap,
      ?bookMap,
    ];

    final numericOrderId =
        _readIntFromAny(all, const ['orderId', 'OrderId']) ?? parsed.numericOrderId;
    final rawOrderNo = _readStringFromAny(
      all,
      const ['orderNo', 'orderNumber', 'orderCode'],
    );
    final resolvedOrderId = rawOrderNo ??
        (numericOrderId != null
            ? 'ORD-$numericOrderId'
            : (parsed.orderId ?? 'ORD-PENDING'));

    final orderItemId =
        _readIntFromAny(all, const ['orderItemId', 'OrderItemId', 'itemId']) ??
            parsed.orderItemId;
    final bookId =
        _readIntFromAny(all, const ['bookId', 'BookId']) ?? parsed.bookId;
    final listingId =
        _readIntFromAny(all, const ['listingId', 'ListingId']) ?? parsed.listingId;

    final copyCode = _readStringFromAny(
          all,
          const ['code', 'copyCode', 'qrCode', 'copyId'],
        ) ??
        parsed.lookupCode;

    final title = _readStringFromAny(
          all,
          const ['bookTitle', 'title', 'bookName', 'name'],
        ) ??
        'Book Copy ($copyCode)';
    final author =
        _readStringFromAny(all, const ['author', 'authorName', 'writer']) ??
            'T9A Library';
    final cover = _readStringFromAny(
      all,
      const ['bookCoverUrl', 'coverImage', 'coverImageUrl', 'imageUrl', 'thumbnail'],
    );

    final customerName = _readStringFromAny(
          [?buyerMap, ...all],
          const ['customerName', 'buyerName', 'readerName', 'fullName', 'name'],
        ) ??
        fallbackCustomerName;
    final customerContact = _readStringFromAny(
          [?buyerMap, ...all],
          const ['customerContact', 'phone', 'phoneNumber', 'mobile', 'contact'],
        ) ??
        fallbackContact;
    final location = _readStringFromAny(
          all,
          const [
            'deliveryLocation',
            'deliveryAddress',
            'shippingAddress',
            'cafeAddress',
            'cafeName',
            'hubName',
            'location',
          ],
        ) ??
        'T9A Collection Hub';

    final statusRaw = _readStringFromAny(
      all,
      const ['orderStatus', 'deliveryStatus', 'copyStatus', 'status', 'custodyStatus'],
    );
    final status = OrderDeliveryStatus.fromBackend(statusRaw);

    final price = _readDoubleFromAny(
          all,
          const ['price', 'totalAmount', 'amount', 'rentalFee', 'rentAmount'],
        ) ??
        0.0;
    final condition = _readStringFromAny(
          all,
          const ['condition', 'bookCondition', 'copyCondition'],
        ) ??
        'Good';

    final orderDate = _readDateFromAny(
          all,
          const ['orderDate', 'createdAt', 'placedOn'],
        ) ??
        DateTime.now();
    final receivedDate = _readDateFromAny(
      all,
      const ['deliveredOn', 'receivedDate', 'scannedOutAt', 'handedOverAt'],
    );
    final returnedDate = _readDateFromAny(
      all,
      const ['returnedAt', 'returnedDate', 'scannedInAt'],
    );

    return ScannedBookOrder(
      orderId: resolvedOrderId,
      numericOrderId: numericOrderId,
      orderItemId: orderItemId,
      bookId: bookId,
      listingId: listingId,
      copyId: copyCode,
      copyCode: copyCode,
      bookTitle: title,
      author: author,
      bookCoverUrl: cover,
      customerName: customerName,
      customerContact: customerContact,
      deliveryLocation: location,
      orderDate: orderDate,
      receivedDate: receivedDate,
      returnedDate: returnedDate,
      status: status,
      price: price,
      condition: condition,
    );
  }

  static Map<String, dynamic>? _mapAt(
    Map<String, dynamic> source,
    List<String> keys,
  ) {
    for (final k in keys) {
      final v = source[k];
      if (v is Map<String, dynamic>) return v;
    }
    return null;
  }

  static String? _readStringFromAny(
    List<Map<String, dynamic>> maps,
    List<String> keys,
  ) {
    for (final map in maps) {
      for (final key in keys) {
        final v = map[key];
        if (v is String && v.trim().isNotEmpty) return v.trim();
        if (v is num) return v.toString();
      }
    }
    return null;
  }

  static int? _readIntFromAny(
    List<Map<String, dynamic>> maps,
    List<String> keys,
  ) {
    for (final map in maps) {
      for (final key in keys) {
        final v = map[key];
        if (v is num) return v.toInt();
        if (v is String) {
          final parsed = int.tryParse(v.trim());
          if (parsed != null) return parsed;
        }
      }
    }
    return null;
  }

  static double? _readDoubleFromAny(
    List<Map<String, dynamic>> maps,
    List<String> keys,
  ) {
    for (final map in maps) {
      for (final key in keys) {
        final v = map[key];
        if (v is num) return v.toDouble();
        if (v is String) {
          final parsed = double.tryParse(v.trim());
          if (parsed != null) return parsed;
        }
      }
    }
    return null;
  }

  static DateTime? _readDateFromAny(
    List<Map<String, dynamic>> maps,
    List<String> keys,
  ) {
    final raw = _readStringFromAny(maps, keys);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }
}
