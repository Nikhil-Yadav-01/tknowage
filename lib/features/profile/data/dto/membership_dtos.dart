// Membership Plans & Perks DTOs
// Matches https://api.tknowage.in/api/Membership/*
import 'dart:convert';

class MembershipPlanDto {
  final int planId;
  final String planName;
  final String? tagLine;
  final double price;
  final String billingCycle;
  final int durationInMonths;
  final bool isActive;
  final List<MembershipFeatureItemDto> features;

  const MembershipPlanDto({
    required this.planId,
    required this.planName,
    this.tagLine,
    required this.price,
    required this.billingCycle,
    required this.durationInMonths,
    this.isActive = true,
    this.features = const [],
  });

  factory MembershipPlanDto.fromJson(Map<String, dynamic> json) {
    List<MembershipFeatureItemDto> parsedFeatures = [];

    // Safely handles backend returning features as stringified JSON, List, or ""
    final rawFeatures = json['features'] ?? json['Features'];
    if (rawFeatures is String && rawFeatures.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(rawFeatures);
        if (decoded is List) {
          parsedFeatures = decoded
              .whereType<Map<String, dynamic>>()
              .map(MembershipFeatureItemDto.fromJson)
              .toList();
        }
      } catch (_) {}
    } else if (rawFeatures is List) {
      parsedFeatures = rawFeatures
          .whereType<Map<String, dynamic>>()
          .map(MembershipFeatureItemDto.fromJson)
          .toList();
    }

    return MembershipPlanDto(
      planId: (json['planId'] as num?)?.toInt() ??
          (json['PlanId'] as num?)?.toInt() ??
          0,
      planName: (json['planName'] ?? json['PlanName'])?.toString().trim() ?? '',
      tagLine: (json['tagLine'] ?? json['TagLine'])?.toString(),
      price: ((json['price'] ?? json['Price']) as num?)?.toDouble() ?? 0.0,
      billingCycle:
          (json['billingCycle'] ?? json['BillingCycle'])?.toString().trim() ??
              'MONTHLY',
      durationInMonths: (json['durationInMonths'] as num?)?.toInt() ??
          (json['DurationInMonths'] as num?)?.toInt() ??
          1,
      isActive: (json['isActive'] as bool?) ??
          (json['IsActive'] as bool?) ??
          true,
      features: parsedFeatures,
    );
  }
}

class MembershipFeatureItemDto {
  final int? featureId;
  final String featureTitle;
  final String? iconName;

  const MembershipFeatureItemDto({
    this.featureId,
    required this.featureTitle,
    this.iconName,
  });

  factory MembershipFeatureItemDto.fromJson(Map<String, dynamic> json) {
    return MembershipFeatureItemDto(
      featureId: json['FeatureId'] as int? ?? json['featureId'] as int?,
      featureTitle: json['FeatureTitle'] as String? ?? json['featureTitle'] as String? ?? '',
      iconName: json['IconName'] as String? ?? json['iconName'] as String?,
    );
  }
}

class MembershipBuyRequestDto {
  final int planId;

  const MembershipBuyRequestDto({required this.planId});

  Map<String, dynamic> toJson() => {'planId': planId};
}

class MembershipVerifyRequestDto {
  final String purchaseNo;
  final String razorpayOrderId;
  final String razorpayPaymentId;
  final String razorpaySignature;

  const MembershipVerifyRequestDto({
    required this.purchaseNo,
    required this.razorpayOrderId,
    required this.razorpayPaymentId,
    required this.razorpaySignature,
  });

  Map<String, dynamic> toJson() => {
        'purchaseNo': purchaseNo,
        'razorpayOrderId': razorpayOrderId,
        'razorpayPaymentId': razorpayPaymentId,
        'razorpaySignature': razorpaySignature,
      };
}

class MembershipQuoteDto {
  final int planId;
  final String? planName;
  final double baseAmount;
  final double gstAmount;
  final double payableAmount;
  final String currency;

  const MembershipQuoteDto({
    required this.planId,
    this.planName,
    this.baseAmount = 0.0,
    this.gstAmount = 0.0,
    this.payableAmount = 0.0,
    this.currency = 'INR',
  });

  factory MembershipQuoteDto.fromJson(Map<String, dynamic> json) {
    return MembershipQuoteDto(
      planId: _readMembershipInt(json['planId'] ?? json['PlanId']) ?? 0,
      planName: (json['planName'] ?? json['PlanName'])?.toString().trim(),
      baseAmount: _readMembershipDouble(
            json['baseAmount'] ?? json['price'] ?? json['subTotal'],
          ) ??
          0.0,
      gstAmount: _readMembershipDouble(
            json['gstAmount'] ?? json['taxAmount'] ?? json['gst'],
          ) ??
          0.0,
      payableAmount: _readMembershipDouble(
            json['payableAmount'] ??
                json['grandTotal'] ??
                json['totalAmount'] ??
                json['amount'] ??
                json['price'],
          ) ??
          0.0,
      currency: (json['currency']?.toString().trim().isNotEmpty ?? false)
          ? json['currency'].toString().trim()
          : 'INR',
    );
  }
}

class MembershipPurchaseOrderDto {
  final String purchaseNo;
  final String razorpayOrderId;
  final int amountInSubunits;
  final String currency;
  final String? keyId;
  final String? planName;
  final String? status;
  final bool isPaidOrFree;

  const MembershipPurchaseOrderDto({
    required this.purchaseNo,
    required this.razorpayOrderId,
    required this.amountInSubunits,
    this.currency = 'INR',
    this.keyId,
    this.planName,
    this.status,
    this.isPaidOrFree = false,
  });

  factory MembershipPurchaseOrderDto.fromJson(Map<String, dynamic> json) {
    final nested = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    final rawKey = nested['keyId'] ??
        nested['key'] ??
        nested['razorpayKey'] ??
        nested['razorpayKeyId'];
    final keyStr = rawKey?.toString().trim() ?? '';
    final statusStr =
        (nested['status'] ?? nested['paymentStatus'])?.toString().trim();
    final lowerStatus = statusStr?.toLowerCase() ?? '';

    final explicitSubunits = _readMembershipInt(
      nested['amountInPaise'] ??
          nested['amountInSubunits'] ??
          nested['razorpayAmount'] ??
          nested['amount'],
    );
    final rupees = _readMembershipDouble(
      nested['payableAmount'] ?? nested['grandTotal'] ?? nested['totalAmount'],
    );
    final subunits = (explicitSubunits != null && explicitSubunits > 0)
        ? explicitSubunits
        : ((rupees != null && rupees > 0) ? (rupees * 100).round() : 0);

    final rzpOrderId =
        (nested['razorpayOrderId'] ?? nested['orderId'] ?? nested['id'] ?? '')
            .toString()
            .trim();
    final purchaseNo = (nested['purchaseNo'] ??
            nested['purchaseNumber'] ??
            nested['orderNo'] ??
            nested['referenceNo'] ??
            '')
        .toString()
        .trim();

    final freeOrPaidFlag = nested['isFree'] == true ||
        nested['isPaid'] == true ||
        (rzpOrderId.isEmpty &&
            (lowerStatus == 'paid' ||
                lowerStatus == 'active' ||
                lowerStatus == 'completed' ||
                lowerStatus == 'free'));

    return MembershipPurchaseOrderDto(
      purchaseNo: purchaseNo,
      razorpayOrderId: rzpOrderId,
      amountInSubunits: subunits,
      currency: (nested['currency']?.toString().trim().isNotEmpty ?? false)
          ? nested['currency'].toString().trim()
          : 'INR',
      keyId: keyStr.isNotEmpty ? keyStr : null,
      planName: (nested['planName'] ?? nested['membershipName'])
          ?.toString()
          .trim(),
      status: statusStr,
      isPaidOrFree: freeOrPaidFlag,
    );
  }
}

int? _readMembershipInt(dynamic raw) {
  if (raw is int) return raw;
  if (raw is num) return raw.toInt();
  if (raw is String) return int.tryParse(raw.trim());
  return null;
}

double? _readMembershipDouble(dynamic raw) {
  if (raw is num) return raw.toDouble();
  if (raw is String) return double.tryParse(raw.trim());
  return null;
}

/// Exact record schema returned by `GET /api/MembershipPurchase/my`.
class MembershipPurchaseItemDto {
  final String purchaseNo;
  final String planName;
  final int durationInMonths;
  final double planPrice;
  final double gstAmount;
  final double securityAmount;
  final double totalAmount;
  final DateTime? startDate;
  final DateTime? endDate;
  final DateTime? paidDate;
  final String? taxInvoiceNo;
  final String? razorpayPaymentId;

  const MembershipPurchaseItemDto({
    required this.purchaseNo,
    required this.planName,
    this.durationInMonths = 0,
    this.planPrice = 0.0,
    this.gstAmount = 0.0,
    this.securityAmount = 0.0,
    this.totalAmount = 0.0,
    this.startDate,
    this.endDate,
    this.paidDate,
    this.taxInvoiceNo,
    this.razorpayPaymentId,
  });

  bool get isPaid =>
      paidDate != null || (razorpayPaymentId?.trim().isNotEmpty ?? false);

  bool isActiveAt(DateTime now) =>
      isPaid &&
      (startDate == null || !startDate!.isAfter(now)) &&
      (endDate == null || !endDate!.isBefore(now));

  bool isUpcomingAt(DateTime now) =>
      isPaid &&
      startDate != null &&
      startDate!.isAfter(now) &&
      (endDate == null || !endDate!.isBefore(now));

  factory MembershipPurchaseItemDto.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic raw) {
      final s = raw?.toString().trim() ?? '';
      return s.isEmpty ? null : DateTime.tryParse(s);
    }

    return MembershipPurchaseItemDto(
      purchaseNo: json['purchaseNo']?.toString().trim() ?? '',
      planName: json['planName']?.toString().trim() ?? '',
      durationInMonths: _readMembershipInt(json['durationInMonths']) ?? 0,
      planPrice: _readMembershipDouble(json['planPrice']) ?? 0.0,
      gstAmount: _readMembershipDouble(json['gstAmount']) ?? 0.0,
      securityAmount: _readMembershipDouble(json['securityAmount']) ?? 0.0,
      totalAmount: _readMembershipDouble(json['totalAmount']) ?? 0.0,
      startDate: parseDate(json['startDate']),
      endDate: parseDate(json['endDate']),
      paidDate: parseDate(json['paidDate']),
      taxInvoiceNo: json['taxInvoiceNo']?.toString().trim(),
      razorpayPaymentId: json['razorpayPaymentId']?.toString().trim(),
    );
  }

  static List<MembershipPurchaseItemDto> listFromResponse(dynamic data) {
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(MembershipPurchaseItemDto.fromJson)
          .toList();
    }
    if (data is Map<String, dynamic>) {
      final items = data['items'] ?? data['data'];
      if (items is List) {
        return items
            .whereType<Map<String, dynamic>>()
            .map(MembershipPurchaseItemDto.fromJson)
            .toList();
      }
      if (data.containsKey('purchaseNo') && data.containsKey('planName')) {
        return [MembershipPurchaseItemDto.fromJson(data)];
      }
    }
    return const [];
  }

  static const Set<String> _freeTierLabels = {
    'free',
    'free tier',
    'free reader',
    'free plan',
    'none',
    'null',
  };

  /// Returns `true` when [raw] represents a non-Free paid tier name.
  static bool isPaidTierName(String? raw) {
    final clean = raw?.trim() ?? '';
    return clean.isNotEmpty && !_freeTierLabels.contains(clean.toLowerCase());
  }

  /// Returns the first paid tier name from [candidates], or `'Free'`.
  static String pickFirstPaidTier(Iterable<String?> candidates) {
    for (final c in candidates) {
      if (isPaidTierName(c)) return c!.trim();
    }
    return 'Free';
  }

  /// Resolves the currently active paid [planName] from [items] at [now],
  /// falling back to the earliest upcoming non-expired paid purchase if queued.
  static String? resolveActivePlanName(
    List<MembershipPurchaseItemDto> items, {
    DateTime? now,
  }) {
    final clock = now ?? DateTime.now();
    final activeNow = items
        .where((item) => isPaidTierName(item.planName) && item.isActiveAt(clock))
        .toList();
    if (activeNow.isNotEmpty) {
      activeNow.sort((a, b) {
        final aKey = a.paidDate ?? a.startDate ?? DateTime(1970);
        final bKey = b.paidDate ?? b.startDate ?? DateTime(1970);
        return bKey.compareTo(aKey);
      });
      return activeNow.first.planName;
    }

    final upcoming = items
        .where(
          (item) => isPaidTierName(item.planName) && item.isUpcomingAt(clock),
        )
        .toList();
    if (upcoming.isNotEmpty) {
      upcoming.sort((a, b) => a.startDate!.compareTo(b.startDate!));
      return upcoming.first.planName;
    }
    return null;
  }
}
