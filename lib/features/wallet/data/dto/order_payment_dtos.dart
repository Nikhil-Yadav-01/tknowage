// Order Creation, Razorpay Payment & Invoicing DTOs
// Matches https://api.tknowage.in/api/Order/* and /api/Seller/Invoice/*

class CreateOrderRequestDto {
  final String addressId; // RFC 4122 UUID string
  final int paymentModeId; // 1 = Razorpay / Online, 2 = CashOnDelivery
  final String? couponCode;
  final String? remarks;

  const CreateOrderRequestDto({
    required this.addressId,
    required this.paymentModeId,
    this.couponCode,
    this.remarks,
  });

  Map<String, dynamic> toJson() => {
    'addressId': addressId,
    'paymentModeId': paymentModeId,
    if (couponCode != null) 'couponCode': couponCode,
    if (remarks != null) 'remarks': remarks,
  };
}

class CreateOrderResponseDto {
  final String orderNo;
  final double totalAmount;

  const CreateOrderResponseDto({
    required this.orderNo,
    required this.totalAmount,
  });

  factory CreateOrderResponseDto.fromJson(Map<String, dynamic> json) {
    return CreateOrderResponseDto(
      orderNo: json['orderNo'] as String? ?? '',
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class CreateRazorpayOrderRequestDto {
  final String orderNo;

  const CreateRazorpayOrderRequestDto({required this.orderNo});

  Map<String, dynamic> toJson() => {'orderNo': orderNo};
}

class RazorpayOrderResponseDto {
  final String orderNo;
  final String razorpayOrderId;
  final int amountInSubunits; // amount in paise
  final String currency;

  const RazorpayOrderResponseDto({
    required this.orderNo,
    required this.razorpayOrderId,
    required this.amountInSubunits,
    this.currency = 'INR',
  });

  factory RazorpayOrderResponseDto.fromJson(Map<String, dynamic> json) {
    return RazorpayOrderResponseDto(
      orderNo: json['orderNo'] as String? ?? '',
      razorpayOrderId: json['razorpayOrderId'] as String? ?? '',
      amountInSubunits: json['amount'] as int? ?? 0,
      currency: json['currency'] as String? ?? 'INR',
    );
  }
}

class VerifyRazorpayPaymentDto {
  final String orderNo;
  final String razorpayOrderId;
  final String razorpayPaymentId;
  final String razorpaySignature;

  const VerifyRazorpayPaymentDto({
    required this.orderNo,
    required this.razorpayOrderId,
    required this.razorpayPaymentId,
    required this.razorpaySignature,
  });

  Map<String, dynamic> toJson() => {
    'orderNo': orderNo,
    'razorpayOrderId': razorpayOrderId,
    'razorpayPaymentId': razorpayPaymentId,
    'razorpaySignature': razorpaySignature,
  };
}

class UserOrderSummaryDto {
  final String orderNo;
  final DateTime? orderDate;
  final double totalAmount;
  final String? status;
  final int totalItems;

  const UserOrderSummaryDto({
    required this.orderNo,
    this.orderDate,
    required this.totalAmount,
    this.status,
    this.totalItems = 1,
  });

  factory UserOrderSummaryDto.fromJson(Map<String, dynamic> json) {
    return UserOrderSummaryDto(
      orderNo: json['orderNo'] as String? ?? '',
      orderDate: json['orderDate'] != null ? DateTime.tryParse(json['orderDate'].toString()) : null,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String?,
      totalItems: json['totalItems'] as int? ?? 1,
    );
  }
}


// ============================================================================
// Refunds, Payment Sync & Seller Reports
// ============================================================================

class ProcessRefundRequestDto {
  final String orderNo;
  final String refundReason;
  final String? gatewayRefundId;

  const ProcessRefundRequestDto({
    required this.orderNo,
    required this.refundReason,
    this.gatewayRefundId,
  });

  Map<String, dynamic> toJson() => {
    'orderNo': orderNo,
    'refundReason': refundReason,
    if (gatewayRefundId != null) 'gatewayRefundId': gatewayRefundId,
  };
}

class UpdatePaymentStatusRequestDto {
  final String orderNo;
  final bool isSuccess;
  final String? gatewayTxnId;

  const UpdatePaymentStatusRequestDto({
    required this.orderNo,
    required this.isSuccess,
    this.gatewayTxnId,
  });

  Map<String, dynamic> toJson() => {
    'orderNo': orderNo,
    'isSuccess': isSuccess,
    if (gatewayTxnId != null) 'gatewayTxnId': gatewayTxnId,
  };
}

class SellerReportSummaryDto {
  final double totalAmount;
  final int totalCount;
  final DateTime? fromDate;
  final DateTime? toDate;

  const SellerReportSummaryDto({
    this.totalAmount = 0.0,
    this.totalCount = 0,
    this.fromDate,
    this.toDate,
  });

  factory SellerReportSummaryDto.fromJson(Map<String, dynamic> json) {
    return SellerReportSummaryDto(
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? (json['revenue'] as num?)?.toDouble() ?? 0.0,
      totalCount: json['totalCount'] as int? ?? json['count'] as int? ?? 0,
      fromDate: json['fromDate'] != null ? DateTime.tryParse(json['fromDate'].toString()) : null,
      toDate: json['toDate'] != null ? DateTime.tryParse(json['toDate'].toString()) : null,
    );
  }
}

class SellerInvoiceDto {
  final int orderId;
  final String? invoiceNo;
  final DateTime? invoiceDate;
  final double subtotal;
  final double taxAmount;
  final double totalAmount;
  final String? downloadUrl;

  const SellerInvoiceDto({
    required this.orderId,
    this.invoiceNo,
    this.invoiceDate,
    this.subtotal = 0.0,
    this.taxAmount = 0.0,
    this.totalAmount = 0.0,
    this.downloadUrl,
  });

  factory SellerInvoiceDto.fromJson(Map<String, dynamic> json) {
    return SellerInvoiceDto(
      orderId: json['orderId'] as int? ?? 0,
      invoiceNo: json['invoiceNo'] as String?,
      invoiceDate: json['invoiceDate'] != null ? DateTime.tryParse(json['invoiceDate'].toString()) : null,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      taxAmount: (json['taxAmount'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      downloadUrl: json['downloadUrl'] as String?,
    );
  }
}
