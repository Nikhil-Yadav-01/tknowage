import '../../../../core/network/api_endpoints.dart';
import '../../domain/models/user_order.dart';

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

List<Map<String, dynamic>> _extractList(
  dynamic data,
  List<String> candidateKeys,
) {
  if (data is List) {
    return data.whereType<Map<String, dynamic>>().toList();
  }
  if (data is Map<String, dynamic>) {
    for (final key in candidateKeys) {
      final value = data[key];
      if (value is List) {
        return value.whereType<Map<String, dynamic>>().toList();
      }
    }
  }
  return const [];
}

/// Parses both `GET /api/Order/Order/user` and `GET /api/RentRequest/my-orders`
/// into combined [UserOrder] domain records without filtering out purchases or
/// pending/cancelled/refunded orders.
class UserOrderDto {
  const UserOrderDto._();

  static List<UserOrder> listFromOrdersResponse(
    dynamic data, {
    bool defaultRental = false,
  }) {
    final rawOrders = _extractList(
      data,
      const ['orders', 'items', 'records', 'requests', 'data'],
    );
    final grouped = <String, UserOrder>{};

    for (var i = 0; i < rawOrders.length; i++) {
      final parsed = _parseOrder(
        rawOrders[i],
        index: i,
        defaultRental: defaultRental,
      );
      if (parsed == null) continue;
      final dedupeKey = parsed.orderNo.trim().isNotEmpty
          ? parsed.orderNo.trim().toLowerCase()
          : parsed.id;
      final existing = grouped[dedupeKey];
      if (existing == null) {
        grouped[dedupeKey] = parsed;
      } else {
        final mergedItems = [...existing.items, ...parsed.items];
        final mergedCategory = _resolveCategory(mergedItems);
        grouped[dedupeKey] = UserOrder(
          id: existing.id,
          orderId: existing.orderId ?? parsed.orderId,
          orderNo: existing.orderNo,
          category: mergedCategory,
          statusLabel: existing.statusLabel,
          lifecycleBucket: existing.lifecycleBucket,
          createdAt: existing.createdAt ?? parsed.createdAt,
          totalAmount: existing.totalAmount > 0
              ? existing.totalAmount
              : parsed.totalAmount,
          paymentMode: existing.paymentMode.isNotEmpty
              ? existing.paymentMode
              : parsed.paymentMode,
          paymentStatus: existing.paymentStatus ?? parsed.paymentStatus,
          deliveryAddress: existing.deliveryAddress ?? parsed.deliveryAddress,
          invoiceNo: existing.invoiceNo ?? parsed.invoiceNo,
          items: mergedItems,
        );
      }
    }
    return grouped.values.toList();
  }

  static List<UserOrder> listFromMembershipsResponse(dynamic data) {
    final rawList = _extractList(
      data,
      const ['purchases', 'memberships', 'items', 'records', 'data'],
    );
    final result = <UserOrder>[];
    for (var i = 0; i < rawList.length; i++) {
      final json = rawList[i];
      final purchaseNo = _readString(
            json,
            const ['purchaseNo', 'orderNo', 'referenceNo', 'id'],
          ) ??
          'MEM-${i + 1}';
      final planName = _readString(
            json,
            const ['planName', 'membershipName', 'tierName', 'title', 'name'],
          ) ??
          'Membership Plan';
      final durationInMonths = _readInt(json, const ['durationInMonths']);
      final durationDays =
          _readInt(json, const ['durationDays', 'validityDays']);
      final billingCycle = _readString(
        json,
        const ['billingCycle', 'duration', 'interval'],
      );
      final startDate = _readDate(json, const ['startDate']);
      final validUntil =
          _readDate(json, const ['endDate', 'validUntil', 'expiryDate']);
      final paidDate = _readDate(json, const ['paidDate']);
      final razorpayPaymentId = _readString(json, const ['razorpayPaymentId']);
      final createdAt = paidDate ??
          _readDate(
            json,
            const ['purchasedAt', 'createdAt', 'startDate', 'date'],
          );
      final amount = _readDouble(
            json,
            const ['payableAmount', 'totalAmount', 'amount', 'planPrice', 'price'],
          ) ??
          0.0;
      final now = DateTime.now();
      final explicitStatus = _readString(
        json,
        const ['status', 'paymentStatus', 'orderStatus'],
      );
      final hasPaidProof = paidDate != null || razorpayPaymentId != null;
      final inferredStatus = explicitStatus ??
          (hasPaidProof
              ? ((startDate != null && startDate.isAfter(now))
                  ? 'Upcoming'
                  : (validUntil != null && validUntil.isBefore(now)
                      ? 'Completed'
                      : 'Active'))
              : null);
      final paymentStatus = _readString(json, const ['paymentStatus']) ??
          (hasPaidProof ? 'Paid' : null);
      final paymentMode = razorpayPaymentId != null
          ? 'Online (Razorpay)'
          : _resolvePaymentMode(json);
      final invoiceNo = _readString(
        json,
        const ['taxInvoiceNo', 'invoiceNo', 'invoiceNumber'],
      );

      final subtitleParts = <String>[
        ?billingCycle,
        if (billingCycle == null && (durationInMonths ?? 0) > 0)
          '$durationInMonths month${durationInMonths == 1 ? '' : 's'}',
        if (billingCycle == null &&
            (durationInMonths ?? 0) == 0 &&
            (durationDays ?? 0) > 0)
          '$durationDays days validity',
        if (validUntil != null)
          'Valid until ${validUntil.day.toString().padLeft(2, '0')}/${validUntil.month.toString().padLeft(2, '0')}/${validUntil.year}',
      ];

      final bucket = inferredStatus?.toLowerCase() == 'upcoming'
          ? OrderLifecycleBucket.active
          : _classifyBucket(
              inferredStatus,
              paymentStatus: paymentStatus,
              isMembership: true,
            );
      final statusLabel = _formatStatusLabel(inferredStatus, bucket);

      result.add(
        UserOrder(
          id: 'mem-$purchaseNo-$i',
          orderId: _readInt(json, const ['orderId', 'id']),
          orderNo: purchaseNo,
          category: OrderCategory.membership,
          statusLabel: statusLabel,
          lifecycleBucket: bucket,
          createdAt: createdAt,
          totalAmount: amount,
          paymentMode: paymentMode,
          paymentStatus: paymentStatus,
          invoiceNo: invoiceNo,
          items: [
            UserOrderLineItem(
              title: planName,
              subtitle: subtitleParts.isNotEmpty
                  ? subtitleParts.join(' • ')
                  : 'Membership Subscription',
              quantity: 1,
              unitPrice: amount,
              subtotal: amount,
              status: statusLabel,
            ),
          ],
        ),
      );
    }
    return result;
  }

  static UserOrder? _parseOrder(
    Map<String, dynamic> json, {
    required int index,
    required bool defaultRental,
  }) {
    final orderId = _readInt(json, const ['orderId', 'id']);
    final orderNo = _readString(
          json,
          const ['orderNo', 'orderNumber', 'referenceNo', 'requestNo', 'orderId', 'id'],
        ) ??
        'ORD-${index + 1}';

    final rawRequests = _extractList(json, const ['requests']);
    final rawEvents = _extractList(json, const ['events']);

    final rawStatus = _readString(
          json,
          const ['orderStatus', 'status', 'requestStatus', 'paymentStatus'],
        ) ??
        _resolveRentRequestFallbackStatus(json, rawRequests, rawEvents);
    final paymentStatus = _readString(json, const ['paymentStatus']);
    final createdAt = _readDate(
          json,
          const ['orderDate', 'createdAt', 'createdDate', 'date', 'requestedAt'],
        ) ??
        (rawRequests.isNotEmpty
            ? _readDate(
                rawRequests.first,
                const ['requestedAt', 'respondedAt', 'readyAt'],
              )
            : null) ??
        (rawEvents.isNotEmpty
            ? _readDate(rawEvents.last, const ['createdDate', 'createdAt'])
            : null);
    final totalAmount = _readDouble(
      json,
      const [
        'grandTotal',
        'payableAmount',
        'totalAmount',
        'amount',
        'price',
        'subTotal',
      ],
    );
    final paymentMode = _resolvePaymentMode(json);
    final deliveryAddress = _readString(
      json,
      const [
        'deliveryAddress',
        'shippingAddress',
        'cafeAddress',
        'hubAddress',
        'addressLine1',
        'address',
      ],
    );
    final invoiceNo = _readString(json, const ['invoiceNo', 'invoiceNumber']);

    final nested = json['items'] ??
        json['orderItems'] ??
        json['books'] ??
        json['OrderItems'];

    final parsedItems = <UserOrderLineItem>[];
    if (nested is List) {
      for (final rawItem in nested) {
        if (rawItem is! Map<String, dynamic>) continue;
        final item = _parseLineItem(rawItem, defaultRental: defaultRental);
        if (item.title.isNotEmpty ||
            item.listingId > 0 ||
            (item.bookId ?? 0) > 0 ||
            item.subtotal > 0) {
          parsedItems.add(item);
        }
      }
    }

    if (parsedItems.isEmpty) {
      final single = _parseLineItem(json, defaultRental: defaultRental);
      if (single.title.isNotEmpty) {
        parsedItems.add(single);
      } else if (totalAmount != null ||
          rawRequests.isNotEmpty ||
          rawEvents.isNotEmpty ||
          defaultRental) {
        final lister = rawRequests.isNotEmpty
            ? _readString(rawRequests.first, const ['listerName'])
            : null;
        final mode = _readString(json, const ['modeName', 'modeCode']) ??
            (rawRequests.isNotEmpty
                ? _readString(rawRequests.first, const ['chosenModeName', 'originalMode'])
                : null);
        final latestEvent = rawEvents.isNotEmpty
            ? _readString(rawEvents.last, const ['eventText'])
            : null;
        final fallbackSubtitle = [
          ?lister,
          ?mode,
        ].join(' • ');
        parsedItems.add(
          UserOrderLineItem(
            title: latestEvent ?? (defaultRental ? 'Rental Order #$orderNo' : 'Order #$orderNo'),
            subtitle: fallbackSubtitle,
            isRental: defaultRental,
            unitPrice: totalAmount ?? 0.0,
            subtotal: totalAmount ?? 0.0,
          ),
        );
      }
    }

    if (parsedItems.isEmpty) return null;

    final resolvedTotal = totalAmount ??
        parsedItems.fold<double>(0.0, (sum, item) => sum + item.subtotal);
    final bucket = _classifyBucket(rawStatus, paymentStatus: paymentStatus);
    final statusLabel = _formatStatusLabel(rawStatus, bucket);

    return UserOrder(
      id: 'ord-$orderNo-$index',
      orderId: orderId,
      orderNo: orderNo,
      category: _resolveCategory(parsedItems),
      statusLabel: statusLabel,
      lifecycleBucket: bucket,
      createdAt: createdAt,
      totalAmount: resolvedTotal,
      paymentMode: paymentMode,
      paymentStatus: paymentStatus,
      deliveryAddress: deliveryAddress,
      invoiceNo: invoiceNo,
      items: parsedItems,
    );
  }

  static String? _resolveRentRequestFallbackStatus(
    Map<String, dynamic> json,
    List<Map<String, dynamic>> requests,
    List<Map<String, dynamic>> events,
  ) {
    if (events.isNotEmpty) {
      final code = _readString(events.last, const ['eventCode'])?.toUpperCase();
      switch (code) {
        case 'READY':
          return 'Ready for Delivery';
        case 'ACCEPTED':
          return 'Accepted';
        case 'REQUESTED':
          return 'Pending Approval';
        case 'DELIVERED':
          return 'Delivered';
        case 'RETURNED':
          return 'Returned';
        case 'REJECTED':
          return 'Rejected';
        case 'CANCELLED':
          return 'Cancelled';
      }
    }
    if (requests.isNotEmpty) {
      final reqStatus = _readInt(requests.first, const ['status']);
      switch (reqStatus) {
        case 1:
          return 'Pending Approval';
        case 2:
          return 'Accepted';
        case 3:
          return 'Rejected';
      }
    }
    final orderStatusId = _readInt(json, const ['orderStatusId']);
    if (orderStatusId != null) {
      return switch (orderStatusId) {
        1 => 'Pending Payment',
        2 => 'Confirmed',
        3 => 'Processing',
        4 => 'Shipped',
        5 => 'Delivered',
        6 => 'Cancelled',
        _ => null,
      };
    }
    return null;
  }

  static UserOrderLineItem _parseLineItem(
    Map<String, dynamic> json, {
    required bool defaultRental,
  }) {
    final txId = _readInt(json, const ['transactionTypeId', 'listingType']);
    final txName = _readString(
      json,
      const ['transactionTypeName', 'listingTypeName', 'orderType'],
    )?.toLowerCase();
    final rentDays = _readInt(json, const ['rentDays', 'durationDays']) ?? 0;
    final rentPerDay = _readDouble(json, const ['rentPerDay', 'rentPrice']);
    final isRental = (txName?.contains('rent') ?? false) ||
        txId == 2 ||
        (txName == null &&
            txId != 1 &&
            (rentDays > 0 || (rentPerDay ?? 0) > 0 || defaultRental));

    final quantity = (_readInt(json, const ['quantity', 'qty']) ?? 1).clamp(1, 999);
    final unitPrice = _readDouble(
          json,
          const ['unitPrice', 'salePrice', 'price', 'listingPrice', 'rentPerDay'],
        ) ??
        0.0;
    final subtotal = _readDouble(
          json,
          const [
            'subtotal',
            'totalAmount',
            'itemTotal',
            'amount',
            'price',
            'salePrice',
          ],
        ) ??
        unitPrice * quantity;
    final listingId =
        _readInt(json, const ['listingId', 'bookListingId', 'bookId']) ?? 0;
    final bookId = _readInt(json, const ['bookId', 'BookId']);
    final explicitTitle = _readString(json, const ['title', 'bookTitle', 'name']);
    final resolvedTitle = explicitTitle ??
        (listingId > 0
            ? 'Book Listing #$listingId'
            : ((bookId ?? 0) > 0 ? 'Book #$bookId' : ''));
    final rawCover = _readString(
      json,
      const ['coverImage', 'coverImageUrl', 'imageUrl', 'bookImage'],
    );
    final resolvedCover = rawCover != null
        ? ApiEndpoints.resolveMediaUrl(rawCover)
        : null;

    return UserOrderLineItem(
      listingId: listingId,
      bookId: bookId,
      title: resolvedTitle,
      subtitle: _readString(json, const ['author', 'authorName']) ?? '',
      coverImageUrl: resolvedCover?.isNotEmpty == true ? resolvedCover : null,
      isRental: isRental,
      quantity: quantity,
      rentalDays: rentDays,
      unitPrice: unitPrice,
      subtotal: subtotal,
      status: _readString(json, const ['itemStatus', 'status']),
    );
  }

  static OrderCategory _resolveCategory(List<UserOrderLineItem> items) {
    final hasRental = items.any((i) => i.isRental);
    final hasPurchase = items.any((i) => !i.isRental);
    if (hasRental && hasPurchase) return OrderCategory.mixed;
    if (hasRental) return OrderCategory.rental;
    return OrderCategory.purchase;
  }

  static String _resolvePaymentMode(Map<String, dynamic> json) {
    final explicit = _readString(
      json,
      const ['paymentModeName', 'paymentMethod', 'paymentMode'],
    );
    if (explicit != null) return explicit;
    final modeId = _readInt(json, const ['paymentModeId']);
    if (modeId == 2) return 'Cash on Delivery';
    if (modeId == 1) return 'Online (Razorpay)';
    return '';
  }

  static OrderLifecycleBucket _classifyBucket(
    String? rawStatus, {
    String? paymentStatus,
    bool isMembership = false,
  }) {
    final combined =
        '${rawStatus ?? ''} ${paymentStatus ?? ''}'.toLowerCase().trim();
    if (combined.contains('cancel') ||
        combined.contains('refund') ||
        combined.contains('fail') ||
        combined.contains('reject') ||
        combined.contains('void')) {
      return OrderLifecycleBucket.cancelled;
    }
    if (combined.contains('deliver') ||
        combined.contains('return') ||
        combined.contains('complete') ||
        combined.contains('closed') ||
        combined.contains('settled') ||
        (isMembership &&
            (combined.contains('paid') ||
                combined.contains('success') ||
                combined.contains('active')))) {
      return OrderLifecycleBucket.completed;
    }
    return OrderLifecycleBucket.active;
  }

  static String _formatStatusLabel(
    String? rawStatus,
    OrderLifecycleBucket bucket,
  ) {
    if (rawStatus != null && rawStatus.trim().isNotEmpty) {
      return rawStatus.trim();
    }
    return switch (bucket) {
      OrderLifecycleBucket.active => 'Active',
      OrderLifecycleBucket.completed => 'Completed',
      OrderLifecycleBucket.cancelled => 'Cancelled',
    };
  }
}
