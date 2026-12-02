/// Pure Dart domain model representing active filter criteria in Explore.
///
/// Has ZERO Flutter or Riverpod dependencies.
enum ExploreServiceType { rent, buy, both }

enum ExploreBookCondition { all, newBook, likeNew, good, used, old }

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
    this.serviceType = ExploreServiceType.both,
    this.minPrice = 0,
    this.maxPrice = 2000,
    this.maxDistance = 20,
    this.condition = ExploreBookCondition.all,
    this.availableNow = true,
    this.cafePickup = false,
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
    serviceType: ExploreServiceType.values.firstWhere(
      (e) => e.name == json['serviceType'],
      orElse: () => ExploreServiceType.both,
    ),
    minPrice: (json['minPrice'] as num?)?.toDouble() ?? 0,
    maxPrice: (json['maxPrice'] as num?)?.toDouble() ?? 2000,
    maxDistance: (json['maxDistance'] as num?)?.toDouble() ?? 20,
    condition: ExploreBookCondition.values.firstWhere(
      (e) => e.name == json['condition'],
      orElse: () => ExploreBookCondition.all,
    ),
    availableNow: json['availableNow'] as bool? ?? true,
    cafePickup: json['cafePickup'] as bool? ?? false,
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
