class BookAvailabilityLocation {
  final String id;
  final String name;
  final String distance;
  final String type; // e.g. 'cafe', 'store', 'library'

  const BookAvailabilityLocation({
    required this.id,
    required this.name,
    required this.distance,
    this.type = 'cafe',
  });

  BookAvailabilityLocation copyWith({
    String? id,
    String? name,
    String? distance,
    String? type,
  }) {
    return BookAvailabilityLocation(
      id: id ?? this.id,
      name: name ?? this.name,
      distance: distance ?? this.distance,
      type: type ?? this.type,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'distance': distance,
      'type': type,
    };
  }

  factory BookAvailabilityLocation.fromJson(Map<String, dynamic> json) {
    return BookAvailabilityLocation(
      id: json['id'] as String,
      name: json['name'] as String,
      distance: json['distance'] as String,
      type: json['type'] as String? ?? 'cafe',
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
          type == other.type;

  @override
  int get hashCode => Object.hash(id, name, distance, type);
}
