/// Pure Dart model for the server-computed checkout quote returned by
/// `POST /api/Order/Order/Checkout?addressId=<uuid>` (`summary[0]`).
class CheckoutPreviewSummary {
  final double subTotal;
  final double deliveryCharge;
  final double platformFee;
  final double gstAmount;
  final double securityMoney;
  final double discount;
  final double grandTotal;
  final bool isFreeDelivery;
  final bool isDeliveryAvailable;
  final String? deliveryMessage;

  const CheckoutPreviewSummary({
    required this.subTotal,
    this.deliveryCharge = 0.0,
    this.platformFee = 0.0,
    this.gstAmount = 0.0,
    this.securityMoney = 0.0,
    this.discount = 0.0,
    required this.grandTotal,
    this.isFreeDelivery = false,
    this.isDeliveryAvailable = true,
    this.deliveryMessage,
  });

  factory CheckoutPreviewSummary.fromJson(Map<String, dynamic> json) {
    final rawMessage = json['deliveryMessage']?.toString().trim();
    return CheckoutPreviewSummary(
      subTotal: _toDouble(json['subTotal']),
      deliveryCharge: _toDouble(json['deliveryCharge']),
      platformFee: _toDouble(json['platformFee']),
      gstAmount: _toDouble(json['gstAmount']),
      securityMoney: _toDouble(json['securityMoney']),
      discount: _toDouble(json['discount']),
      grandTotal: _toDouble(json['grandTotal']),
      isFreeDelivery: json['isFreeDelivery'] == true,
      isDeliveryAvailable: json['isDeliveryAvailable'] != false,
      deliveryMessage:
          (rawMessage != null && rawMessage.isNotEmpty) ? rawMessage : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'subTotal': subTotal,
        'deliveryCharge': deliveryCharge,
        'platformFee': platformFee,
        'gstAmount': gstAmount,
        'securityMoney': securityMoney,
        'discount': discount,
        'grandTotal': grandTotal,
        'isFreeDelivery': isFreeDelivery,
        'isDeliveryAvailable': isDeliveryAvailable,
        if (deliveryMessage != null) 'deliveryMessage': deliveryMessage,
      };

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim()) ?? 0.0;
    return 0.0;
  }
}
