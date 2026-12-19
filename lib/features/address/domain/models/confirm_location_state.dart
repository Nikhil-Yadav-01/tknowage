class ConfirmLocationState {
  static const String defaultAddressString =
      'Koramangala 4th Block, Bangalore';

  final String selectedLabel;
  final String selectedAddress;
  final String flat;
  final String floor;
  final String landmark;
  final String city;
  final String stateName;
  final String postalCode;
  final String country;
  final bool isDefault;
  final bool isSatelliteView;
  final bool isLocating;
  final bool isSubmitting;
  final double latitude;
  final double longitude;

  const ConfirmLocationState({
    this.selectedLabel = 'Home',
    this.selectedAddress = defaultAddressString,
    this.flat = '',
    this.floor = '',
    this.landmark = '',
    this.city = '',
    this.stateName = '',
    this.postalCode = '',
    this.country = 'India',
    this.isDefault = false,
    this.isSatelliteView = false,
    this.isLocating = false,
    this.isSubmitting = false,
    this.latitude = 12.9352,
    this.longitude = 77.6245,
  });

  bool get isFlatValid => flat.trim().isNotEmpty;
  bool get isAddressValid => selectedAddress.trim().isNotEmpty;
  bool get canSave => isFlatValid && isAddressValid && !isSubmitting;

  Map<String, String> toAddressPayload() => {
        'label': selectedLabel,
        'address': selectedAddress.trim(),
        'flat': flat.trim(),
        'floor': floor.trim(),
        'landmark': landmark.trim(),
        'city': city.trim(),
        'state': stateName.trim(),
        'postalCode': postalCode.trim(),
        'country': country.trim(),
        'isDefault': isDefault ? 'true' : 'false',
        'latitude': latitude.toStringAsFixed(6),
        'longitude': longitude.toStringAsFixed(6),
      };

  ConfirmLocationState copyWith({
    String? selectedLabel,
    String? selectedAddress,
    String? flat,
    String? floor,
    String? landmark,
    String? city,
    String? stateName,
    String? postalCode,
    String? country,
    bool? isDefault,
    bool? isSatelliteView,
    bool? isLocating,
    bool? isSubmitting,
    double? latitude,
    double? longitude,
  }) {
    return ConfirmLocationState(
      selectedLabel: selectedLabel ?? this.selectedLabel,
      selectedAddress: selectedAddress ?? this.selectedAddress,
      flat: flat ?? this.flat,
      floor: floor ?? this.floor,
      landmark: landmark ?? this.landmark,
      city: city ?? this.city,
      stateName: stateName ?? this.stateName,
      postalCode: postalCode ?? this.postalCode,
      country: country ?? this.country,
      isDefault: isDefault ?? this.isDefault,
      isSatelliteView: isSatelliteView ?? this.isSatelliteView,
      isLocating: isLocating ?? this.isLocating,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConfirmLocationState &&
          runtimeType == other.runtimeType &&
          selectedLabel == other.selectedLabel &&
          selectedAddress == other.selectedAddress &&
          flat == other.flat &&
          floor == other.floor &&
          landmark == other.landmark &&
          city == other.city &&
          stateName == other.stateName &&
          postalCode == other.postalCode &&
          country == other.country &&
          isDefault == other.isDefault &&
          isSatelliteView == other.isSatelliteView &&
          isLocating == other.isLocating &&
          isSubmitting == other.isSubmitting &&
          latitude == other.latitude &&
          longitude == other.longitude;

  @override
  int get hashCode => Object.hash(
        selectedLabel,
        selectedAddress,
        flat,
        floor,
        landmark,
        city,
        stateName,
        postalCode,
        country,
        isDefault,
        isSatelliteView,
        isLocating,
        isSubmitting,
        latitude,
        longitude,
      );
}

/// Strongly typed query parameter for navigation to ConfirmLocationScreen.
class ConfirmLocationQuery {
  final String? initialAddress;
  final double? initialLatitude;
  final double? initialLongitude;
  final bool isPickerMode;

  const ConfirmLocationQuery({
    this.initialAddress,
    this.initialLatitude,
    this.initialLongitude,
    this.isPickerMode = false,
  });
}
