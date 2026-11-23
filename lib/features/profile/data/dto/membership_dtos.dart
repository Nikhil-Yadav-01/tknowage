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

    // Safely handles backend returning features as stringified JSON or List
    final rawFeatures = json['features'];
    if (rawFeatures is String && rawFeatures.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawFeatures);
        if (decoded is List) {
          parsedFeatures = decoded
              .map((e) => MembershipFeatureItemDto.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      } catch (_) {}
    } else if (rawFeatures is List) {
      parsedFeatures = rawFeatures
          .map((e) => MembershipFeatureItemDto.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return MembershipPlanDto(
      planId: json['planId'] as int? ?? 0,
      planName: json['planName'] as String? ?? '',
      tagLine: json['tagLine'] as String?,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      billingCycle: json['billingCycle'] as String? ?? 'MONTHLY',
      durationInMonths: json['durationInMonths'] as int? ?? 1,
      isActive: json['isActive'] as bool? ?? true,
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
