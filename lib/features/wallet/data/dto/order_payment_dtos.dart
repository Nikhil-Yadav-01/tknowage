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
  final int? numericOrderId;
  final String orderNo;
  final double totalAmount;

  const CreateOrderResponseDto({
    this.numericOrderId,
    required this.orderNo,
    required this.totalAmount,
  });

  factory CreateOrderResponseDto.fromJson(Map<String, dynamic> json) {
    final parsedId = _parseInt(json['orderId']);
    final payableAmountPaise = _parseDouble(json['payableAmount']);
    return CreateOrderResponseDto(
      numericOrderId: parsedId > 0 ? parsedId : null,
      orderNo: (json['orderNo'] ?? '').toString().trim(),
      totalAmount: payableAmountPaise / 100.0,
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
  final String? keyId;

  const RazorpayOrderResponseDto({
    required this.orderNo,
    required this.razorpayOrderId,
    required this.amountInSubunits,
    this.currency = 'INR',
    this.keyId,
  });

  factory RazorpayOrderResponseDto.fromJson(Map<String, dynamic> json) {
    final keyStr = (json['razorpayKeyId'] ?? '').toString().trim();
    return RazorpayOrderResponseDto(
      orderNo: (json['orderNo'] ?? '').toString().trim(),
      razorpayOrderId: (json['razorpayOrderId'] ?? '').toString().trim(),
      amountInSubunits: _parseInt(json['amountInPaise']),
      currency: (json['currency'] as String?)?.trim().isNotEmpty == true
          ? json['currency'].toString().trim()
          : 'INR',
      keyId: keyStr.isNotEmpty ? keyStr : null,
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
  final int? orderId;
  final String orderNo;
  final DateTime? orderDate;
  final double totalAmount;
  final String? status;
  final int totalItems;

  const UserOrderSummaryDto({
    this.orderId,
    required this.orderNo,
    this.orderDate,
    required this.totalAmount,
    this.status,
    this.totalItems = 1,
  });

  factory UserOrderSummaryDto.fromJson(Map<String, dynamic> json) {
    final dynamic rawOrderNo =
        json['orderNo'] ?? json['orderNumber'] ?? json['orderId'] ?? json['id'];
    final parsedId = _parseInt(json['orderId'] ?? json['id'], fallback: 0);
    final dynamic rawDate =
        json['orderDate'] ?? json['createdAt'] ?? json['createdDate'] ?? json['date'];
    return UserOrderSummaryDto(
      orderId: parsedId > 0 ? parsedId : null,
      orderNo: rawOrderNo?.toString() ?? '',
      orderDate: rawDate != null ? DateTime.tryParse(rawDate.toString()) : null,
      totalAmount:
          _parseDouble(json['grandTotal'] ?? json['totalAmount'] ?? json['amount']),
      status: (json['status'] ?? json['orderStatus'])?.toString(),
      totalItems: _parseInt(json['totalItems'] ?? json['itemCount'], fallback: 1),
    );
  }

  static List<UserOrderSummaryDto> listFromResponse(dynamic data) =>
      _extractMapList(data, const ['orders', 'items', 'records', 'data'])
          .map(UserOrderSummaryDto.fromJson)
          .toList();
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
  final double pendingAmount;
  final int totalCount;
  final int totalSalesTransactions;
  final int totalRentalTransactions;
  final int booksSold;
  final int booksRented;
  final double revenueBeforeGst;
  final double gstAmount;
  final DateTime? fromDate;
  final DateTime? toDate;

  const SellerReportSummaryDto({
    this.totalAmount = 0.0,
    this.pendingAmount = 0.0,
    this.totalCount = 0,
    this.totalSalesTransactions = 0,
    this.totalRentalTransactions = 0,
    this.booksSold = 0,
    this.booksRented = 0,
    this.revenueBeforeGst = 0.0,
    this.gstAmount = 0.0,
    this.fromDate,
    this.toDate,
  });

  factory SellerReportSummaryDto.fromJson(Map<String, dynamic> json) {
    return SellerReportSummaryDto(
      totalAmount: _parseDouble(json['TotalRevenue']),
      totalCount: _parseInt(json['TotalTransactions']),
      totalSalesTransactions: _parseInt(json['TotalSalesTransactions']),
      totalRentalTransactions: _parseInt(json['TotalRentalTransactions']),
      booksSold: _parseInt(json['BooksSold']),
      booksRented: _parseInt(json['BooksRented']),
      revenueBeforeGst: _parseDouble(json['RevenueBeforeGST']),
      gstAmount: _parseDouble(json['GSTAmount']),
    );
  }

  static SellerReportSummaryDto fromResponse(dynamic data) {
    if (data is SellerReportSummaryDto) return data;
    if (data is num) return SellerReportSummaryDto(totalAmount: data.toDouble());
    if (data is List) {
      double sum = 0.0;
      for (final row in data) {
        if (row is Map<String, dynamic>) {
          sum += _parseDouble(
            row['TotalAmount'] ??
                row['sellerTotalAmount'] ??
                row['TotalRevenue'],
          );
        }
      }
      return SellerReportSummaryDto(totalAmount: sum, totalCount: data.length);
    }
    if (data is Map<String, dynamic>) {
      final inner = data['summary'] ?? data['report'];
      if (inner is Map<String, dynamic>) {
        return SellerReportSummaryDto.fromJson(inner);
      }
      return SellerReportSummaryDto.fromJson(data);
    }
    return const SellerReportSummaryDto();
  }
}

class SellerTransactionDto {
  final String id;
  final int? orderId;
  final String? orderNo;
  final String title;
  final double amount;
  final DateTime? date;
  final String status;
  final String? type;
  final String? paymentStatus;
  final String? paymentMode;
  final int? quantity;

  const SellerTransactionDto({
    required this.id,
    this.orderId,
    this.orderNo,
    required this.title,
    required this.amount,
    this.date,
    this.status = '',
    this.type,
    this.paymentStatus,
    this.paymentMode,
    this.quantity,
  });

  factory SellerTransactionDto.fromJson(Map<String, dynamic> json) {
    final int parsedOrderId = _parseInt(json['OrderId']);
    final String? orderNo = json['OrderNo']?.toString().trim();
    final String rawId = (orderNo?.isNotEmpty == true
            ? orderNo
            : (json['ScrollNo'] ?? json['OrderItemId'] ?? json['OrderId'] ?? ''))
        .toString();
    final String rawTitle = (json['Title'] ?? '').toString().trim();
    final String fallbackTitle = orderNo != null && orderNo.isNotEmpty
        ? 'Order #$orderNo'
        : 'Book Transaction';
    final dynamic rawDate = json['TransactionDate'];
    final String orderStatus = (json['OrderStatus'] ?? '').toString().trim();
    final String paymentStatus = (json['PaymentStatus'] ?? '').toString().trim();
    final String paymentMode = (json['PaymentMode'] ?? '').toString().trim();
    final int parsedQty = _parseInt(json['Quantity']);

    return SellerTransactionDto(
      id: rawId,
      orderId: parsedOrderId > 0 ? parsedOrderId : null,
      orderNo: orderNo,
      title: rawTitle.isNotEmpty ? rawTitle : fallbackTitle,
      amount: _parseDouble(json['TotalAmount']),
      date: rawDate != null ? DateTime.tryParse(rawDate.toString()) : null,
      status: orderStatus.isNotEmpty ? orderStatus : paymentStatus,
      type: json['TransactionType']?.toString(),
      paymentStatus: paymentStatus.isNotEmpty ? paymentStatus : null,
      paymentMode: paymentMode.isNotEmpty ? paymentMode : null,
      quantity: parsedQty > 0 ? parsedQty : null,
    );
  }

  static List<SellerTransactionDto> listFromResponse(dynamic data) =>
      _extractMapList(data, const ['transactions', 'items', 'records', 'data'])
          .map(SellerTransactionDto.fromJson)
          .toList();
}

class SellerInvoiceDto {
  final int orderId;
  final String? orderNo;
  final String? invoiceNo;
  final DateTime? invoiceDate;
  final String? buyerName;
  final String? paymentMode;
  final String? paymentStatus;
  final String? orderStatus;
  final double subtotal;
  final double discountAmount;
  final double taxAmount;
  final double totalAmount;
  final String? downloadUrl;

  const SellerInvoiceDto({
    required this.orderId,
    this.orderNo,
    this.invoiceNo,
    this.invoiceDate,
    this.buyerName,
    this.paymentMode,
    this.paymentStatus,
    this.orderStatus,
    this.subtotal = 0.0,
    this.discountAmount = 0.0,
    this.taxAmount = 0.0,
    this.totalAmount = 0.0,
    this.downloadUrl,
  });

  factory SellerInvoiceDto.fromJson(Map<String, dynamic> json) {
    final dynamic rawDate = json['invoiceDate'];
    return SellerInvoiceDto(
      orderId: _parseInt(json['orderId']),
      orderNo: json['orderNo']?.toString(),
      invoiceNo: json['invoiceNo']?.toString(),
      invoiceDate: rawDate != null ? DateTime.tryParse(rawDate.toString()) : null,
      buyerName: json['buyerName']?.toString(),
      paymentMode: json['paymentMode']?.toString(),
      paymentStatus: json['paymentStatus']?.toString(),
      orderStatus: json['orderStatus']?.toString(),
      subtotal: _parseDouble(json['sellerSubTotal']),
      discountAmount: _parseDouble(json['sellerDiscountAmount']),
      taxAmount: _parseDouble(json['sellerGSTAmount']),
      totalAmount: _parseDouble(json['sellerTotalAmount']),
    );
  }

  static List<SellerInvoiceDto> listFromResponse(dynamic data) =>
      _extractMapList(data, const ['invoices', 'items', 'records', 'data'])
          .map(SellerInvoiceDto.fromJson)
          .toList();
}

double _parseDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim()) ?? 0.0;
  return 0.0;
}

int _parseInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? fallback;
  return fallback;
}

List<Map<String, dynamic>> _extractMapList(
  dynamic data,
  List<String> keys,
) {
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
