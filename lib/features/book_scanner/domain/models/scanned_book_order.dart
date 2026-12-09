import 'scan_mode.dart';

/// Current delivery/custody state of a scanned book order or copy.
enum OrderDeliveryStatus {
  pending,
  dispatched,
  delivered,
  returned,
  cancelled;

  String get displayName {
    switch (this) {
      case OrderDeliveryStatus.pending:
        return 'Pending Dispatch';
      case OrderDeliveryStatus.dispatched:
        return 'Out for Delivery';
      case OrderDeliveryStatus.delivered:
        return 'Delivered';
      case OrderDeliveryStatus.returned:
        return 'Returned';
      case OrderDeliveryStatus.cancelled:
        return 'Cancelled';
    }
  }

  static OrderDeliveryStatus fromBackend(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    if (normalized.contains('return')) {
      return OrderDeliveryStatus.returned;
    }
    if (normalized.contains('deliver') ||
        normalized.contains('receiv') ||
        normalized.contains('hand') ||
        normalized.contains('active') ||
        normalized.contains('rented')) {
      return OrderDeliveryStatus.delivered;
    }
    if (normalized.contains('cancel')) {
      return OrderDeliveryStatus.cancelled;
    }
    if (normalized.contains('dispatch') ||
        normalized.contains('ship') ||
        normalized.contains('transit') ||
        normalized.contains('out')) {
      return OrderDeliveryStatus.dispatched;
    }
    return OrderDeliveryStatus.pending;
  }
}

/// Immutable verified order & physical book copy resolved from a scanned QR/barcode.
class ScannedBookOrder {
  final String orderId;
  final int? numericOrderId;
  final int? orderItemId;
  final int? bookId;
  final int? listingId;
  final String copyId;
  final String copyCode;
  final String bookTitle;
  final String author;
  final String? bookCoverUrl;
  final String customerName;
  final String customerContact;
  final String deliveryLocation;
  final DateTime orderDate;
  final DateTime? receivedDate;
  final DateTime? returnedDate;
  final OrderDeliveryStatus status;
  final double price;
  final String condition;

  const ScannedBookOrder({
    required this.orderId,
    this.numericOrderId,
    this.orderItemId,
    this.bookId,
    this.listingId,
    required this.copyId,
    String? copyCode,
    required this.bookTitle,
    required this.author,
    this.bookCoverUrl,
    required this.customerName,
    required this.customerContact,
    required this.deliveryLocation,
    required this.orderDate,
    this.receivedDate,
    this.returnedDate,
    required this.status,
    required this.price,
    this.condition = 'Good',
  }) : copyCode = copyCode ?? copyId;

  bool get isDelivered => status == OrderDeliveryStatus.delivered;
  bool get isReturned => status == OrderDeliveryStatus.returned;

  /// Resolves the recommended action (`receive` vs `returnBook`) when opened in `auto` mode.
  BookScanMode resolveActionMode(BookScanMode requestedMode) {
    if (requestedMode != BookScanMode.auto) return requestedMode;
    if (status == OrderDeliveryStatus.delivered) {
      return BookScanMode.returnBook;
    }
    return BookScanMode.receive;
  }

  String get formattedPrice {
    if (price <= 0) return 'Confirmed Order';
    return 'Rs.${price.toStringAsFixed(0)}';
  }

  String get formattedOrderDate => _formatShortDate(orderDate);

  String get formattedReceivedDate =>
      receivedDate != null ? _formatDateTime(receivedDate!) : 'Pending';

  String get formattedReturnedDate =>
      returnedDate != null ? _formatDateTime(returnedDate!) : 'Pending';

  static String _formatShortDate(DateTime dt) {
    const months = [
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
    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
  }

  static String _formatDateTime(DateTime dt) {
    const months = [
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
    final local = dt.toLocal();
    final hour12 =
        local.hour == 0 ? 12 : (local.hour > 12 ? local.hour - 12 : local.hour);
    final amPm = local.hour >= 12 ? 'PM' : 'AM';
    final min = local.minute.toString().padLeft(2, '0');
    return '${local.day.toString().padLeft(2, '0')} '
        '${months[local.month - 1]} ${local.year}, '
        '${hour12.toString().padLeft(2, '0')}:$min $amPm';
  }

  ScannedBookOrder copyWith({
    String? orderId,
    int? numericOrderId,
    int? orderItemId,
    int? bookId,
    int? listingId,
    String? copyId,
    String? copyCode,
    String? bookTitle,
    String? author,
    String? bookCoverUrl,
    String? customerName,
    String? customerContact,
    String? deliveryLocation,
    DateTime? orderDate,
    DateTime? receivedDate,
    DateTime? returnedDate,
    OrderDeliveryStatus? status,
    double? price,
    String? condition,
  }) {
    return ScannedBookOrder(
      orderId: orderId ?? this.orderId,
      numericOrderId: numericOrderId ?? this.numericOrderId,
      orderItemId: orderItemId ?? this.orderItemId,
      bookId: bookId ?? this.bookId,
      listingId: listingId ?? this.listingId,
      copyId: copyId ?? this.copyId,
      copyCode: copyCode ?? this.copyCode,
      bookTitle: bookTitle ?? this.bookTitle,
      author: author ?? this.author,
      bookCoverUrl: bookCoverUrl ?? this.bookCoverUrl,
      customerName: customerName ?? this.customerName,
      customerContact: customerContact ?? this.customerContact,
      deliveryLocation: deliveryLocation ?? this.deliveryLocation,
      orderDate: orderDate ?? this.orderDate,
      receivedDate: receivedDate ?? this.receivedDate,
      returnedDate: returnedDate ?? this.returnedDate,
      status: status ?? this.status,
      price: price ?? this.price,
      condition: condition ?? this.condition,
    );
  }
}
