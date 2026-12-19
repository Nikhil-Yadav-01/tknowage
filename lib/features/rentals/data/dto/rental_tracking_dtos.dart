// Rental & Physical Book Tracking DTOs
// Matches https://api.tknowage.in/api/BookTracking/*, /api/Order/Order/user,
// and /api/Order/Order/UpdateRentalBookCondition

import '../../../../core/network/api_endpoints.dart';

int? _readInt(Map<String, dynamic> json, List<String> keys) {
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

double? _readDouble(Map<String, dynamic> json, List<String> keys) {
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

String? _readString(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is String && value.trim().isNotEmpty) return value.trim();
    if (value is num) return value.toString();
  }
  return null;
}

DateTime? _readDate(Map<String, dynamic> json, List<String> keys) {
  final raw = _readString(json, keys);
  if (raw == null) return null;
  return DateTime.tryParse(raw);
}

class BookTrackingMovementDto {
  final int bookId;
  final int? listingId;
  final int? orderId;
  final int? orderItemId;
  final String? fromLocation;
  final String? toLocation;
  final String? movementType;
  final String? currentOwnerId;
  final String? remarks;
  final DateTime? timestamp;

  const BookTrackingMovementDto({
    required this.bookId,
    this.listingId,
    this.orderId,
    this.orderItemId,
    this.fromLocation,
    this.toLocation,
    this.movementType,
    this.currentOwnerId,
    this.remarks,
    this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'bookId': bookId,
    if (listingId != null) 'listingId': listingId,
    if (orderId != null) 'orderId': orderId,
    if (orderItemId != null) 'orderItemId': orderItemId,
    if (fromLocation != null) 'fromLocation': fromLocation,
    if (toLocation != null) 'toLocation': toLocation,
    if (movementType != null) 'movementType': movementType,
    if (currentOwnerId != null) 'currentOwnerId': currentOwnerId,
    if (remarks != null) 'remarks': remarks,
  };

  factory BookTrackingMovementDto.fromJson(Map<String, dynamic> json) {
    return BookTrackingMovementDto(
      bookId: _readInt(json, const ['bookId', 'BookId']) ?? 0,
      listingId: _readInt(json, const ['listingId', 'ListingId']),
      orderId: _readInt(json, const ['orderId', 'OrderId']),
      orderItemId: _readInt(json, const ['orderItemId', 'OrderItemId']),
      fromLocation: _readString(json, const ['fromLocation', 'FromLocation']),
      toLocation: _readString(json, const ['toLocation', 'ToLocation', 'location']),
      movementType: _readString(json, const ['movementType', 'MovementType', 'status']),
      currentOwnerId: _readString(json, const ['currentOwnerId', 'CurrentOwnerId']),
      remarks: _readString(json, const ['remarks', 'Remarks', 'notes']),
      timestamp: _readDate(
        json,
        const ['movedAt', 'movementDate', 'createdAt', 'timestamp', 'date'],
      ),
    );
  }

  static List<BookTrackingMovementDto> listFromResponse(dynamic data) {
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(BookTrackingMovementDto.fromJson)
          .toList();
    }
    if (data is Map<String, dynamic>) {
      for (final key in const ['movements', 'history', 'tracking', 'items', 'data']) {
        final nested = data[key];
        if (nested is List) {
          return nested
              .whereType<Map<String, dynamic>>()
              .map(BookTrackingMovementDto.fromJson)
              .toList();
        }
      }
      if (data.containsKey('bookId') ||
          data.containsKey('movementType') ||
          data.containsKey('toLocation')) {
        return [BookTrackingMovementDto.fromJson(data)];
      }
    }
    return const <BookTrackingMovementDto>[];
  }
}

class RentalOrderItemDto {
  final String orderNo;
  final int? orderId;
  final int? orderItemId;
  final int listingId;
  final int? bookId;
  final String title;
  final String author;
  final String coverImage;
  final double amount;
  final double? rentalFee;
  final double? securityDeposit;
  final double? serviceCharge;
  final double? refundedDeposit;
  final double? rentPerDay;
  final int? rentDays;
  final String? status;
  final String? paymentStatus;
  final String? transactionType;
  final DateTime? orderDate;
  final DateTime? pickupDate;
  final DateTime? dueDate;
  final DateTime? returnedDate;
  final bool awaitingDelivery;
  final String? cafeName;
  final String? cafeAddress;
  final String? cafeCity;
  final String? cafeImage;
  final double? cafeLatitude;
  final double? cafeLongitude;

  const RentalOrderItemDto({
    required this.orderNo,
    this.orderId,
    this.orderItemId,
    required this.listingId,
    this.bookId,
    required this.title,
    this.author = '',
    required this.coverImage,
    required this.amount,
    this.rentalFee,
    this.securityDeposit,
    this.serviceCharge,
    this.refundedDeposit,
    this.rentPerDay,
    this.rentDays,
    this.status,
    this.paymentStatus,
    this.transactionType,
    this.orderDate,
    this.pickupDate,
    this.dueDate,
    this.returnedDate,
    this.awaitingDelivery = false,
    this.cafeName,
    this.cafeAddress,
    this.cafeCity,
    this.cafeImage,
    this.cafeLatitude,
    this.cafeLongitude,
  });

  RentalOrderItemDto copyWith({
    int? bookId,
    String? title,
    String? author,
    String? coverImage,
    double? securityDeposit,
    String? status,
    DateTime? pickupDate,
    DateTime? dueDate,
    DateTime? returnedDate,
    bool? awaitingDelivery,
    double? refundedDeposit,
    String? cafeName,
    String? cafeAddress,
  }) {
    return RentalOrderItemDto(
      orderNo: orderNo,
      orderId: orderId,
      orderItemId: orderItemId,
      listingId: listingId,
      bookId: bookId ?? this.bookId,
      title: title ?? this.title,
      author: author ?? this.author,
      coverImage: coverImage ?? this.coverImage,
      amount: amount,
      rentalFee: rentalFee,
      securityDeposit: securityDeposit ?? this.securityDeposit,
      serviceCharge: serviceCharge,
      refundedDeposit: refundedDeposit ?? this.refundedDeposit,
      rentPerDay: rentPerDay,
      rentDays: rentDays,
      status: status ?? this.status,
      paymentStatus: paymentStatus,
      transactionType: transactionType,
      orderDate: orderDate,
      pickupDate: pickupDate ?? this.pickupDate,
      dueDate: dueDate ?? this.dueDate,
      returnedDate: returnedDate ?? this.returnedDate,
      awaitingDelivery: awaitingDelivery ?? this.awaitingDelivery,
      cafeName: cafeName ?? this.cafeName,
      cafeAddress: cafeAddress ?? this.cafeAddress,
      cafeCity: cafeCity,
      cafeImage: cafeImage,
      cafeLatitude: cafeLatitude,
      cafeLongitude: cafeLongitude,
    );
  }

  bool get isCancelledOrFailed {
    final s = status?.toLowerCase().trim() ?? '';
    final p = paymentStatus?.toLowerCase().trim() ?? '';
    if (s.contains('cancel') ||
        s.contains('refund') ||
        s.contains('fail') ||
        s.contains('reject') ||
        s.contains('expir') ||
        s.contains('pending payment')) {
      return true;
    }
    return p == 'failed' || p == 'cancelled' || p == 'refunded';
  }

  bool get isCompleted {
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

  DateTime? get effectiveDueDate {
    if (dueDate != null) return dueDate;
    if (awaitingDelivery) return null;
    final anchor = pickupDate ?? orderDate;
    if (anchor != null && (rentDays ?? 0) > 0) {
      return anchor.add(Duration(days: rentDays!));
    }
    return null;
  }

  static List<RentalOrderItemDto> listFromResponse(dynamic data) {
    final List<Map<String, dynamic>> rawOrders;
    if (data is List) {
      rawOrders = data.whereType<Map<String, dynamic>>().toList();
    } else if (data is Map<String, dynamic>) {
      List<Map<String, dynamic>> found = const [];
      for (final key in const ['orders', 'items', 'records', 'data']) {
        final candidate = data[key];
        if (candidate is List) {
          found = candidate.whereType<Map<String, dynamic>>().toList();
          break;
        }
      }
      rawOrders = found;
    } else {
      rawOrders = const [];
    }

    final parsed = <RentalOrderItemDto>[];
    for (final orderJson in rawOrders) {
      parsed.addAll(listFromOrderJson(orderJson));
    }
    return parsed;
  }

  static List<RentalOrderItemDto> listFromOrderJson(
    Map<String, dynamic> orderJson,
  ) {
    final orderNo = _readString(
          orderJson,
          const ['orderNo', 'orderNumber', 'id', 'orderId'],
        ) ??
        'ORD';
    final orderId = _readInt(orderJson, const ['orderId', 'id']);
    final parentStatus = _readString(
      orderJson,
      const ['orderStatus', 'status', 'paymentStatus'],
    );
    final parentPaymentStatus = _readString(orderJson, const ['paymentStatus']);
    final parentOrderDate = _readDate(
      orderJson,
      const ['createdDate', 'orderDate', 'createdAt', 'date'],
    );
    final parentPickupDate = _readDate(
      orderJson,
      const ['pickupDate', 'pickedUpAt', 'deliveredDate'],
    );
    final parentDueDate = _readDate(
      orderJson,
      const ['dueDate', 'returnDueDate', 'endDate', 'expectedReturnDate'],
    );
    final parentReturnedDate = _readDate(
      orderJson,
      const ['returnedDate', 'completedAt'],
    );
    final parentAmount = _readDouble(
      orderJson,
      const ['grandTotal', 'totalAmount', 'amount', 'price', 'subTotal'],
    );
    final parentAddress = _readString(
      orderJson,
      const ['cafeAddress', 'deliveryAddress', 'shippingAddress', 'addressLine1'],
    );
    final parentCafeName = _readString(
      orderJson,
      const ['cafeName', 'hubName', 'collectionPointName', 'vendor'],
    );

    final nested = orderJson['items'] ??
        orderJson['orderItems'] ??
        orderJson['books'] ??
        orderJson['OrderItems'];

    if (nested is List) {
      final results = <RentalOrderItemDto>[];
      for (final rawItem in nested) {
        if (rawItem is! Map<String, dynamic>) continue;
        final item = _fromMap(
          rawItem,
          orderNo: orderNo,
          orderId: orderId,
          fallbackStatus: parentStatus,
          fallbackPaymentStatus: parentPaymentStatus,
          fallbackOrderDate: parentOrderDate,
          fallbackPickupDate: parentPickupDate,
          fallbackDueDate: parentDueDate,
          fallbackReturnedDate: parentReturnedDate,
          fallbackAmount: parentAmount,
          fallbackCafeName: parentCafeName,
          fallbackCafeAddress: parentAddress,
        );
        if (item.title.isNotEmpty || item.listingId > 0 || (item.bookId ?? 0) > 0) {
          results.add(item);
        }
      }
      if (results.isNotEmpty) return results;
    }

    final single = _fromMap(
      orderJson,
      orderNo: orderNo,
      orderId: orderId,
      fallbackStatus: parentStatus,
      fallbackPaymentStatus: parentPaymentStatus,
      fallbackOrderDate: parentOrderDate,
      fallbackPickupDate: parentPickupDate,
      fallbackDueDate: parentDueDate,
      fallbackReturnedDate: parentReturnedDate,
      fallbackAmount: parentAmount,
      fallbackCafeName: parentCafeName,
      fallbackCafeAddress: parentAddress,
    );
    if (single.title.isNotEmpty || single.listingId > 0) {
      return [single];
    }
    return const [];
  }

  static RentalOrderItemDto _fromMap(
    Map<String, dynamic> json, {
    required String orderNo,
    int? orderId,
    String? fallbackStatus,
    String? fallbackPaymentStatus,
    DateTime? fallbackOrderDate,
    DateTime? fallbackPickupDate,
    DateTime? fallbackDueDate,
    DateTime? fallbackReturnedDate,
    double? fallbackAmount,
    String? fallbackCafeName,
    String? fallbackCafeAddress,
  }) {
    final rawCover = _readString(
      json,
      const ['coverImage', 'imageUrl', 'bookImage', 'coverImageUrl'],
    );
    final rawCafeImg = _readString(
      json,
      const ['cafeImage', 'cafeImageUrl', 'hubImage'],
    );
    final txId = _readInt(json, const ['transactionTypeId']);
    final txName = _readString(
          json,
          const ['transactionTypeName', 'listingTypeName', 'orderType'],
        ) ??
        (txId == 2 ? 'Rent' : (txId == 1 ? 'Sale' : null));

    return RentalOrderItemDto(
      orderNo: orderNo,
      orderId: orderId ?? _readInt(json, const ['orderId']),
      orderItemId: _readInt(json, const ['orderItemId', 'id']),
      listingId:
          _readInt(json, const ['listingId', 'bookListingId', 'bookId', 'id']) ??
              0,
      bookId: _readInt(json, const ['bookId', 'BookId']),
      title: _readString(json, const ['title', 'bookTitle', 'name']) ?? '',
      author: _readString(json, const ['author', 'authorName']) ?? '',
      coverImage: ApiEndpoints.resolveMediaUrl(rawCover),
      amount: _readDouble(
            json,
            const ['subtotal', 'totalAmount', 'salePrice', 'price', 'amount'],
          ) ??
          fallbackAmount ??
          0.0,
      rentalFee: _readDouble(json, const ['rentalFee', 'rentAmount']),
      securityDeposit:
          _readDouble(json, const ['securityDeposit', 'securityMoney']),
      serviceCharge:
          _readDouble(json, const ['serviceCharge', 'platformFee']),
      refundedDeposit:
          _readDouble(json, const ['refundedDeposit', 'refundAmount']),
      rentPerDay: _readDouble(json, const ['rentPerDay', 'rentPrice']),
      rentDays: _readInt(json, const ['rentDays', 'durationDays']),
      status: _readString(json, const ['status', 'itemStatus']) ?? fallbackStatus,
      paymentStatus:
          _readString(json, const ['paymentStatus']) ?? fallbackPaymentStatus,
      transactionType: txName,
      orderDate: _readDate(
            json,
            const ['createdDate', 'orderDate', 'createdAt', 'startDate', 'date'],
          ) ??
          fallbackOrderDate,
      pickupDate:
          _readDate(json, const ['pickupDate', 'pickedUpAt']) ??
              fallbackPickupDate,
      dueDate: _readDate(
            json,
            const ['dueDate', 'returnDueDate', 'endDate', 'expectedReturnDate'],
          ) ??
          fallbackDueDate,
      returnedDate:
          _readDate(json, const ['returnedDate', 'completedAt']) ??
              fallbackReturnedDate,
      cafeName: _readString(
            json,
            const ['cafeName', 'hubName', 'collectionPointName', 'vendor'],
          ) ??
          fallbackCafeName,
      cafeAddress: _readString(
            json,
            const ['cafeAddress', 'hubAddress', 'deliveryAddress', 'address'],
          ) ??
          fallbackCafeAddress,
      cafeCity: _readString(json, const ['cafeCity', 'city']),
      cafeImage: rawCafeImg != null
          ? ApiEndpoints.resolveMediaUrl(rawCafeImg)
          : null,
      cafeLatitude: _readDouble(json, const ['cafeLatitude', 'latitude']),
      cafeLongitude: _readDouble(json, const ['cafeLongitude', 'longitude']),
    );
  }
}
