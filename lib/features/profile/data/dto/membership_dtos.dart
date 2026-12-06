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
