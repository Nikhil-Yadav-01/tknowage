class CheckoutOrder {
  final String orderId;
  final String bookTitle;
  final double total;
  final bool isRental;
  final String fullName;
  final String mobile;
  final String deliveryAddress;
  final String status;
  final DateTime placedAt;
  final String? paymentId;
  final String paymentMethod;

  const CheckoutOrder({
    required this.orderId,
    required this.bookTitle,
    required this.total,
    this.isRental = false,
    required this.fullName,
    required this.mobile,
    required this.deliveryAddress,
    this.status = 'Confirmed',
    required this.placedAt,
    this.paymentId,
    this.paymentMethod = 'Razorpay',
  });

  String get formattedTotal => '₹${total.toInt()}';
  String get orderTypeLabel => isRental ? 'Book Rental' : 'Book Purchase';

  CheckoutOrder copyWith({
    String? orderId,
    String? bookTitle,
    double? total,
    bool? isRental,
    String? fullName,
    String? mobile,
    String? deliveryAddress,
    String? status,
    DateTime? placedAt,
    String? paymentId,
    String? paymentMethod,
  }) {
    return CheckoutOrder(
      orderId: orderId ?? this.orderId,
      bookTitle: bookTitle ?? this.bookTitle,
      total: total ?? this.total,
      isRental: isRental ?? this.isRental,
      fullName: fullName ?? this.fullName,
      mobile: mobile ?? this.mobile,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      status: status ?? this.status,
      placedAt: placedAt ?? this.placedAt,
      paymentId: paymentId ?? this.paymentId,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'bookTitle': bookTitle,
      'total': total,
      'isRental': isRental,
      'fullName': fullName,
      'mobile': mobile,
      'deliveryAddress': deliveryAddress,
      'status': status,
      'placedAt': placedAt.toIso8601String(),
      'paymentId': paymentId,
      'paymentMethod': paymentMethod,
    };
  }

  factory CheckoutOrder.fromJson(Map<String, dynamic> json) {
    return CheckoutOrder(
      orderId: json['orderId'] as String,
      bookTitle: json['bookTitle'] as String,
      total: (json['total'] as num).toDouble(),
      isRental: json['isRental'] as bool? ?? false,
      fullName: json['fullName'] as String,
      mobile: json['mobile'] as String,
      deliveryAddress: json['deliveryAddress'] as String,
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
