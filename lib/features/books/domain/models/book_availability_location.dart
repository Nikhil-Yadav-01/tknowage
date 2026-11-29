class BookAvailabilityLocation {
  final String id;
  final String name;
  final String distance;
  final String type; // e.g. 'cafe', 'store', 'library'
  final double? latitude;
  final double? longitude;

  const BookAvailabilityLocation({
    required this.id,
    required this.name,
    required this.distance,
    this.type = 'cafe',
    this.latitude,
    this.longitude,
  });

  bool get hasCoordinates => latitude != null && longitude != null;

  BookAvailabilityLocation copyWith({
    String? id,
    String? name,
    String? distance,
    String? type,
    double? latitude,
    double? longitude,
  }) {
    return BookAvailabilityLocation(
      id: id ?? this.id,
      name: name ?? this.name,
      distance: distance ?? this.distance,
      type: type ?? this.type,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'distance': distance,
      'type': type,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
    };
  }

  factory BookAvailabilityLocation.fromJson(Map<String, dynamic> json) {
    return BookAvailabilityLocation(
      id: json['id'] as String,
      name: json['name'] as String,
      distance: json['distance'] as String,
      type: json['type'] as String? ?? 'cafe',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookAvailabilityLocation &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          distance == other.distance &&
          type == other.type &&
          latitude == other.latitude &&
          longitude == other.longitude;

  @override
  int get hashCode =>
      Object.hash(id, name, distance, type, latitude, longitude);
}
