/// High-level order category across purchases, rentals, mixed carts, and memberships.
enum OrderCategory {
  purchase,
  rental,
  mixed,
  membership,
}

/// Lifecycle bucket used for quick status filtering on the My Orders screen.
enum OrderLifecycleBucket {
  active,
  completed,
  cancelled,
}

/// Single line item belonging to a [UserOrder].
class UserOrderLineItem {
  final int listingId;
  final int? bookId;
  final String title;
  final String subtitle;
  final String? coverImageUrl;
  final bool isRental;
  final int quantity;
  final int rentalDays;
  final double unitPrice;
  final double subtotal;
  final String? status;

  const UserOrderLineItem({
    this.listingId = 0,
    this.bookId,
    required this.title,
    this.subtitle = '',
    this.coverImageUrl,
    this.isRental = false,
    this.quantity = 1,
    this.rentalDays = 0,
    this.unitPrice = 0.0,
    this.subtotal = 0.0,
    this.status,
  });

  String get formattedSubtotal => '₹${subtotal.toInt()}';

  String get transactionLabel {
    if (isRental) {
      return rentalDays > 0 ? 'Rental • ${rentalDays}d' : 'Rental';
    }
    return quantity > 1 ? 'Purchase • Qty $quantity' : 'Purchase';
  }

  UserOrderLineItem copyWith({
    int? listingId,
    int? bookId,
    String? title,
    String? subtitle,
    String? coverImageUrl,
    bool? isRental,
    int? quantity,
    int? rentalDays,
    double? unitPrice,
    double? subtotal,
    String? status,
  }) {
    return UserOrderLineItem(
      listingId: listingId ?? this.listingId,
      bookId: bookId ?? this.bookId,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      isRental: isRental ?? this.isRental,
      quantity: quantity ?? this.quantity,
      rentalDays: rentalDays ?? this.rentalDays,
      unitPrice: unitPrice ?? this.unitPrice,
      subtotal: subtotal ?? this.subtotal,
      status: status ?? this.status,
    );
  }
}

/// Unified order model covering book purchases, book rentals, rent requests,
/// and membership plan purchases across all lifecycle statuses.
class UserOrder {
  final String id;
  final int? orderId;
  final String orderNo;
  final OrderCategory category;
  final String statusLabel;
  final OrderLifecycleBucket lifecycleBucket;
  final DateTime? createdAt;
  final double totalAmount;
  final String paymentMode;
  final String? paymentStatus;
  final String? deliveryAddress;
  final String? invoiceNo;
  final List<UserOrderLineItem> items;

  const UserOrder({
    required this.id,
    this.orderId,
    required this.orderNo,
    required this.category,
    required this.statusLabel,
    required this.lifecycleBucket,
    this.createdAt,
    required this.totalAmount,
    this.paymentMode = '',
    this.paymentStatus,
    this.deliveryAddress,
    this.invoiceNo,
    this.items = const [],
  });

  String get categoryLabel {
    switch (category) {
      case OrderCategory.purchase:
        return 'Purchase';
      case OrderCategory.rental:
        return 'Rental';
      case OrderCategory.mixed:
        return 'Purchase & Rental';
      case OrderCategory.membership:
        return 'Membership';
    }
  }

  String get formattedTotal => '₹${totalAmount.toInt()}';

  bool get hasRentalItem =>
      category == OrderCategory.rental ||
      category == OrderCategory.mixed ||
      items.any((item) => item.isRental);

  /// Whether an invoice can be downloaded for this order.
  ///
  /// Hides the action for cancelled, pending-payment, failed, or expired orders.
  bool get canDownloadInvoice {
    if (lifecycleBucket == OrderLifecycleBucket.cancelled) return false;
    final statusLower = statusLabel.trim().toLowerCase();
    final payLower = (paymentStatus ?? '').trim().toLowerCase();
    const blocked = <String>[
      'cancelled',
      'canceled',
      'pending payment',
      'payment pending',
      'failed',
      'expired',
    ];
    for (final term in blocked) {
      if (statusLower.contains(term) || payLower.contains(term)) {
        return false;
      }
    }
    if (category == OrderCategory.membership) {
      return orderNo.trim().isNotEmpty;
    }
    return orderId != null && orderId! > 0;
  }

  UserOrder copyWith({
    String? id,
    int? orderId,
    String? orderNo,
    OrderCategory? category,
    String? statusLabel,
    OrderLifecycleBucket? lifecycleBucket,
    DateTime? createdAt,
    double? totalAmount,
    String? paymentMode,
    String? paymentStatus,
    String? deliveryAddress,
    String? invoiceNo,
    List<UserOrderLineItem>? items,
  }) {
    return UserOrder(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      orderNo: orderNo ?? this.orderNo,
      category: category ?? this.category,
      statusLabel: statusLabel ?? this.statusLabel,
      lifecycleBucket: lifecycleBucket ?? this.lifecycleBucket,
      createdAt: createdAt ?? this.createdAt,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentMode: paymentMode ?? this.paymentMode,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      invoiceNo: invoiceNo ?? this.invoiceNo,
      items: items ?? this.items,
    );
  }
}

/// Optional buyer invoice breakdown fetched from `GET /api/Order/Invoice/{orderId}`.
class OrderInvoiceDetails {
  final int orderId;
  final String? invoiceNo;
  final DateTime? invoiceDate;
  final double subtotal;
  final double discountAmount;
  final double deliveryFee;
  final double taxAmount;
  final double totalAmount;
  final String? paymentMode;
  final String? paymentStatus;
  final String? downloadUrl;

  const OrderInvoiceDetails({
    required this.orderId,
    this.invoiceNo,
    this.invoiceDate,
    this.subtotal = 0.0,
    this.discountAmount = 0.0,
    this.deliveryFee = 0.0,
    this.taxAmount = 0.0,
    this.totalAmount = 0.0,
    this.paymentMode,
    this.paymentStatus,
    this.downloadUrl,
  });
}

/// Complete aggregated state for the My Orders screen.
class UserOrdersFeedData {
  static const List<String> defaultFilters = [
    'All',
    'Purchases',
    'Rentals',
    'Memberships',
    'Active',
    'Completed',
    'Cancelled',
  ];

  final List<UserOrder> orders;
  final String selectedFilter;
  final String searchQuery;
  final List<String> filters;

  const UserOrdersFeedData({
    required this.orders,
    this.selectedFilter = 'All',
    this.searchQuery = '',
    this.filters = defaultFilters,
  });

  bool get isEmpty => orders.isEmpty;

  List<UserOrder> get filteredOrders {
    final q = searchQuery.trim().toLowerCase();
    return orders.where((order) {
      final matchesFilter = switch (selectedFilter) {
        'All' => true,
        'Purchases' => order.category == OrderCategory.purchase ||
            order.category == OrderCategory.mixed,
        'Rentals' => order.category == OrderCategory.rental ||
            order.category == OrderCategory.mixed,
        'Memberships' => order.category == OrderCategory.membership,
        'Active' => order.lifecycleBucket == OrderLifecycleBucket.active,
        'Completed' => order.lifecycleBucket == OrderLifecycleBucket.completed,
        'Cancelled' => order.lifecycleBucket == OrderLifecycleBucket.cancelled,
        _ => true,
      };

      if (!matchesFilter) return false;
      if (q.isEmpty) return true;

      if (order.orderNo.toLowerCase().contains(q) ||
          order.statusLabel.toLowerCase().contains(q) ||
          (order.invoiceNo?.toLowerCase().contains(q) ?? false)) {
        return true;
      }
      return order.items.any(
        (item) =>
            item.title.toLowerCase().contains(q) ||
            item.subtitle.toLowerCase().contains(q),
      );
    }).toList();
  }

  UserOrdersFeedData copyWith({
    List<UserOrder>? orders,
    String? selectedFilter,
    String? searchQuery,
    List<String>? filters,
  }) {
    return UserOrdersFeedData(
      orders: orders ?? this.orders,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      filters: filters ?? this.filters,
    );
  }
}
