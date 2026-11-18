/// Pure Dart domain model representing active filter criteria in Explore.
///
/// Has ZERO Flutter or Riverpod dependencies.
enum ExploreServiceType { rent, buy, both }

enum ExploreBookCondition { newBook, likeNew, good, used }

class ExploreFilter {
  final ExploreServiceType serviceType;
  final double minPrice;
  final double maxPrice;
  final double maxDistance;
  final ExploreBookCondition condition;
  final bool availableNow;
  final bool cafePickup;
  final bool homeDelivery;

  const ExploreFilter({
    this.serviceType = ExploreServiceType.rent,
    this.minPrice = 0,
    this.maxPrice = 2000,
    this.maxDistance = 12,
    this.condition = ExploreBookCondition.newBook,
    this.availableNow = true,
    this.cafePickup = true,
    this.homeDelivery = false,
  });

  ExploreFilter copyWith({
    ExploreServiceType? serviceType,
    double? minPrice,
    double? maxPrice,
    double? maxDistance,
    ExploreBookCondition? condition,
    bool? availableNow,
    bool? cafePickup,
    bool? homeDelivery,
  }) {
    return ExploreFilter(
      serviceType: serviceType ?? this.serviceType,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      maxDistance: maxDistance ?? this.maxDistance,
      condition: condition ?? this.condition,
      availableNow: availableNow ?? this.availableNow,
      cafePickup: cafePickup ?? this.cafePickup,
      homeDelivery: homeDelivery ?? this.homeDelivery,
    );
  }

  Map<String, dynamic> toJson() => {
    'serviceType': serviceType.name,
    'minPrice': minPrice,
    'maxPrice': maxPrice,
    'maxDistance': maxDistance,
    'condition': condition.name,
    'availableNow': availableNow,
    'cafePickup': cafePickup,
    'homeDelivery': homeDelivery,
  };

  factory ExploreFilter.fromJson(Map<String, dynamic> json) => ExploreFilter(
    serviceType: ExploreServiceType.values.byName(
      json['serviceType'] as String? ?? 'rent',
    ),
    minPrice: (json['minPrice'] as num?)?.toDouble() ?? 0,
    maxPrice: (json['maxPrice'] as num?)?.toDouble() ?? 2000,
    maxDistance: (json['maxDistance'] as num?)?.toDouble() ?? 12,
    condition: ExploreBookCondition.values.byName(
      json['condition'] as String? ?? 'newBook',
    ),
    availableNow: json['availableNow'] as bool? ?? true,
    cafePickup: json['cafePickup'] as bool? ?? true,
    homeDelivery: json['homeDelivery'] as bool? ?? false,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExploreFilter &&
          runtimeType == other.runtimeType &&
          serviceType == other.serviceType &&
          minPrice == other.minPrice &&
          maxPrice == other.maxPrice &&
          maxDistance == other.maxDistance &&
          condition == other.condition &&
          availableNow == other.availableNow &&
          cafePickup == other.cafePickup &&
          homeDelivery == other.homeDelivery;

  @override
  int get hashCode => Object.hash(
    serviceType,
    minPrice,
    maxPrice,
    maxDistance,
    condition,
    availableNow,
    cafePickup,
    homeDelivery,
  );
}
