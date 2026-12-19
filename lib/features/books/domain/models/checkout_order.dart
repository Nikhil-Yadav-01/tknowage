class CheckoutOrder {
  final String orderId;
  final int? numericOrderId;
  final String bookTitle;
  final double total;
  final bool isRental;
  final String fullName;
  final String mobile;
  final String deliveryAddress;
  final String? addressId;
  final int paymentModeId;
  final String? couponCode;
  final double discountAmount;
  final String? remarks;
  final String status;
  final DateTime placedAt;
  final String? paymentId;
  final String paymentMethod;

  const CheckoutOrder({
    required this.orderId,
    this.numericOrderId,
    required this.bookTitle,
    required this.total,
    this.isRental = false,
    required this.fullName,
    required this.mobile,
    required this.deliveryAddress,
    this.addressId,
    this.paymentModeId = 1,
    this.couponCode,
    this.discountAmount = 0.0,
    this.remarks,
    this.status = 'Confirmed',
    required this.placedAt,
    this.paymentId,
    this.paymentMethod = 'Razorpay',
  });

  String get formattedTotal => '₹${total.toInt()}';
  String get orderTypeLabel => isRental ? 'Book Rental' : 'Book Purchase';

  bool get canDownloadInvoice {
    if (numericOrderId == null || numericOrderId! <= 0) return false;
    final lower = status.trim().toLowerCase();
    return !(lower.contains('cancelled') ||
        lower.contains('canceled') ||
        lower.contains('pending payment') ||
        lower.contains('payment pending') ||
        lower.contains('failed') ||
        lower.contains('expired'));
  }

  CheckoutOrder copyWith({
    String? orderId,
    int? numericOrderId,
    String? bookTitle,
    double? total,
    bool? isRental,
    String? fullName,
    String? mobile,
    String? deliveryAddress,
    String? addressId,
    int? paymentModeId,
    String? couponCode,
    double? discountAmount,
    String? remarks,
    String? status,
    DateTime? placedAt,
    String? paymentId,
    String? paymentMethod,
  }) {
    return CheckoutOrder(
      orderId: orderId ?? this.orderId,
      numericOrderId: numericOrderId ?? this.numericOrderId,
      bookTitle: bookTitle ?? this.bookTitle,
      total: total ?? this.total,
      isRental: isRental ?? this.isRental,
      fullName: fullName ?? this.fullName,
      mobile: mobile ?? this.mobile,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      addressId: addressId ?? this.addressId,
      paymentModeId: paymentModeId ?? this.paymentModeId,
      couponCode: couponCode ?? this.couponCode,
      discountAmount: discountAmount ?? this.discountAmount,
      remarks: remarks ?? this.remarks,
      status: status ?? this.status,
      placedAt: placedAt ?? this.placedAt,
      paymentId: paymentId ?? this.paymentId,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      if (numericOrderId != null) 'numericOrderId': numericOrderId,
      'bookTitle': bookTitle,
      'total': total,
      'isRental': isRental,
      'fullName': fullName,
      'mobile': mobile,
      'deliveryAddress': deliveryAddress,
      if (addressId != null) 'addressId': addressId,
      'paymentModeId': paymentModeId,
      if (couponCode != null) 'couponCode': couponCode,
      if (discountAmount > 0) 'discountAmount': discountAmount,
      if (remarks != null) 'remarks': remarks,
      'status': status,
      'placedAt': placedAt.toIso8601String(),
      'paymentId': paymentId,
      'paymentMethod': paymentMethod,
    };
  }

  factory CheckoutOrder.fromJson(Map<String, dynamic> json) {
    return CheckoutOrder(
      orderId: json['orderId'] as String,
      numericOrderId: (json['numericOrderId'] as num?)?.toInt(),
      bookTitle: json['bookTitle'] as String,
      total: (json['total'] as num).toDouble(),
      isRental: json['isRental'] as bool? ?? false,
      fullName: json['fullName'] as String,
      mobile: json['mobile'] as String,
      deliveryAddress: json['deliveryAddress'] as String,
      addressId: json['addressId'] as String?,
      paymentModeId: (json['paymentModeId'] as num?)?.toInt() ?? 1,
      couponCode: json['couponCode'] as String?,
      discountAmount: (json['discountAmount'] as num?)?.toDouble() ?? 0.0,
      remarks: json['remarks'] as String?,
      status: json['status'] as String? ?? 'Confirmed',
      placedAt: DateTime.parse(json['placedAt'] as String),
      paymentId: json['paymentId'] as String?,
      paymentMethod: json['paymentMethod'] as String? ?? 'Razorpay',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CheckoutOrder &&
          runtimeType == other.runtimeType &&
          orderId == other.orderId &&
          bookTitle == other.bookTitle &&
          total == other.total &&
          isRental == other.isRental &&
          fullName == other.fullName &&
          mobile == other.mobile &&
          deliveryAddress == other.deliveryAddress &&
          status == other.status &&
          placedAt == other.placedAt;

  @override
  int get hashCode => Object.hash(
        orderId,
        bookTitle,
        total,
        isRental,
        fullName,
        mobile,
        deliveryAddress,
        status,
        placedAt,
      );
}

class BookCheckoutQuery {
  final String bookTitle;
  final double total;
  final bool isRental;

  const BookCheckoutQuery({
    required this.bookTitle,
    required this.total,
    this.isRental = false,
  });
}
