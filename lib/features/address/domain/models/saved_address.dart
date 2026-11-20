/// Category/type of a saved address.
enum AddressType {
  home,
  work,
  other;

  String get displayName {
    switch (this) {
      case AddressType.home:
        return 'Home';
      case AddressType.work:
        return 'Work';
      case AddressType.other:
        return 'Other';
    }
  }

  static AddressType fromString(String? value) {
    if (value == null) return AddressType.other;
    final lower = value.toLowerCase().trim();
    if (lower == 'home') return AddressType.home;
    if (lower == 'work') return AddressType.work;
    return AddressType.other;
  }
}

/// Pure Dart entity representing a user's saved delivery/pickup address.
class SavedAddress {
  final String id;
  final String title;
  final String address;
  final String distance;
  final AddressType type;
  final bool isDefault;

  const SavedAddress({
    required this.id,
    required this.title,
    required this.address,
    required this.distance,
    this.type = AddressType.other,
    this.isDefault = false,
  });

  SavedAddress copyWith({
    String? id,
    String? title,
    String? address,
    String? distance,
    AddressType? type,
    bool? isDefault,
  }) {
    return SavedAddress(
      id: id ?? this.id,
      title: title ?? this.title,
      address: address ?? this.address,
      distance: distance ?? this.distance,
      type: type ?? this.type,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'address': address,
      'distance': distance,
      'type': type.name,
      'isDefault': isDefault,
    };
  }

  factory SavedAddress.fromJson(Map<String, dynamic> json) {
    return SavedAddress(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      address: json['address'] as String? ?? '',
      distance: json['distance'] as String? ?? 'Distance unavailable',
      type: AddressType.fromString(json['type'] as String?),
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SavedAddress &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          address == other.address &&
          distance == other.distance &&
          type == other.type &&
          isDefault == other.isDefault;

  @override
  int get hashCode => Object.hash(
        id,
        title,
        address,
        distance,
        type,
        isDefault,
      );
}
