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
  final String? addressUuid;
  final String title;
  final String address;
  final String distance;
  final AddressType type;
  final bool isDefault;
  final String? addressLine1;
  final String? addressLine2;
  final String? city;
  final String? state;
  final String? postalCode;
  final String? country;
  final double? latitude;
  final double? longitude;

  const SavedAddress({
    required this.id,
    this.addressUuid,
    required this.title,
    required this.address,
    required this.distance,
    this.type = AddressType.other,
    this.isDefault = false,
    this.addressLine1,
    this.addressLine2,
    this.city,
    this.state,
    this.postalCode,
    this.country,
    this.latitude,
    this.longitude,
  });

  /// Primary display heading derived from structured street line or title.
  String get primaryLine {
    final line1 = addressLine1?.trim() ?? '';
    if (line1.isNotEmpty) return line1;
    final cleanTitle = title.trim();
    if (cleanTitle.isNotEmpty) return cleanTitle;
    return address;
  }

  /// Formatted secondary location line (`City, State - Postal Code`),
  /// excluding duplicate street line and hidden addressLine2.
  String get formattedDetails {
    final locationParts = <String>[
      if ((city?.trim() ?? '').isNotEmpty) city!.trim(),
      if ((state?.trim() ?? '').isNotEmpty) state!.trim(),
    ];
    final pin = postalCode?.trim() ?? '';
    final cityState = locationParts.join(', ');
    if (cityState.isNotEmpty && pin.isNotEmpty) {
      return '$cityState - $pin';
    }
    if (cityState.isNotEmpty) return cityState;
    if (pin.isNotEmpty) return pin;
    final cleanCountry = country?.trim() ?? '';
    if (cleanCountry.isNotEmpty) return cleanCountry;
    return '';
  }

  bool get hasCoordinates =>
      latitude != null &&
      longitude != null &&
      !(latitude == 0 && longitude == 0);

  SavedAddress copyWith({
    String? id,
    String? addressUuid,
    String? title,
    String? address,
    String? distance,
    AddressType? type,
    bool? isDefault,
    String? addressLine1,
    String? addressLine2,
    String? city,
    String? state,
    String? postalCode,
    String? country,
    double? latitude,
    double? longitude,
  }) {
    return SavedAddress(
      id: id ?? this.id,
      addressUuid: addressUuid ?? this.addressUuid,
      title: title ?? this.title,
      address: address ?? this.address,
      distance: distance ?? this.distance,
      type: type ?? this.type,
      isDefault: isDefault ?? this.isDefault,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      city: city ?? this.city,
      state: state ?? this.state,
      postalCode: postalCode ?? this.postalCode,
      country: country ?? this.country,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (addressUuid != null) 'addressUuid': addressUuid,
      'title': title,
      'address': address,
      'distance': distance,
      'type': type.name,
      'isDefault': isDefault,
      if (addressLine1 != null) 'addressLine1': addressLine1,
      if (addressLine2 != null) 'addressLine2': addressLine2,
      if (city != null) 'city': city,
      if (state != null) 'state': state,
      if (postalCode != null) 'postalCode': postalCode,
      if (country != null) 'country': country,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
    };
  }

  factory SavedAddress.fromJson(Map<String, dynamic> json) {
    return SavedAddress(
      id: json['id']?.toString() ?? '',
      addressUuid: (json['addressUuid'] ?? json['addressId'])?.toString(),
      title: json['title'] as String? ?? '',
      address: json['address'] as String? ?? '',
      distance: json['distance'] as String? ?? 'Distance unavailable',
      type: AddressType.fromString(json['type'] as String?),
      isDefault: json['isDefault'] as bool? ?? false,
      addressLine1: json['addressLine1'] as String?,
      addressLine2: json['addressLine2'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      postalCode: json['postalCode'] as String?,
      country: json['country'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SavedAddress &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          addressUuid == other.addressUuid &&
          title == other.title &&
          address == other.address &&
          distance == other.distance &&
          type == other.type &&
          isDefault == other.isDefault &&
          addressLine1 == other.addressLine1 &&
          addressLine2 == other.addressLine2 &&
          city == other.city &&
          state == other.state &&
          postalCode == other.postalCode &&
          country == other.country &&
          latitude == other.latitude &&
          longitude == other.longitude;

  @override
  int get hashCode => Object.hash(
        id,
        addressUuid,
        title,
        address,
        distance,
        type,
        isDefault,
        addressLine1,
        addressLine2,
        city,
        state,
        postalCode,
        country,
        latitude,
        longitude,
      );
}
