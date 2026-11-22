class ConfirmLocationState {
  static const String defaultMapImageUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuAnSFyBdNDOMJYmeeR0C5CKURBNgmCUcA5TIL8KaH13kXxvPrp-M_5TIMN3di3NbcjTiGf9yeaGDJ82Ob_KOyybgPwlT38-_BqJliumvPHcoZEGwnfHDWMCUz_nf84648IUciUJKcfy9mR4XtkpkSxON2yUrb3dqeotXS6nni9zD2h3YC0yeAtGHT15dQj_Wx-5tutllhS8mANlJYrVJmdXOSxf8ZijRYx_whJTR2r4rVjXd5o0x-rW4w';

  static const String defaultAddressString =
      '452 East 57th Street, Manhattan, NY';

  final String selectedLabel;
  final String selectedAddress;
  final String flat;
  final String floor;
  final String landmark;
  final bool isSatelliteView;
  final bool isLocating;
  final bool isSubmitting;
  final String mapImageUrl;
  final double latitude;
  final double longitude;

  const ConfirmLocationState({
    this.selectedLabel = 'Home',
    this.selectedAddress = defaultAddressString,
    this.flat = '',
    this.floor = '',
    this.landmark = '',
    this.isSatelliteView = false,
    this.isLocating = false,
    this.isSubmitting = false,
    this.mapImageUrl = defaultMapImageUrl,
    this.latitude = 40.7589,
    this.longitude = -73.9851,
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
      };

  ConfirmLocationState copyWith({
    String? selectedLabel,
    String? selectedAddress,
    String? flat,
    String? floor,
    String? landmark,
    bool? isSatelliteView,
    bool? isLocating,
    bool? isSubmitting,
    String? mapImageUrl,
    double? latitude,
    double? longitude,
  }) {
    return ConfirmLocationState(
      selectedLabel: selectedLabel ?? this.selectedLabel,
      selectedAddress: selectedAddress ?? this.selectedAddress,
      flat: flat ?? this.flat,
      floor: floor ?? this.floor,
      landmark: landmark ?? this.landmark,
      isSatelliteView: isSatelliteView ?? this.isSatelliteView,
      isLocating: isLocating ?? this.isLocating,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      mapImageUrl: mapImageUrl ?? this.mapImageUrl,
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
          isSatelliteView == other.isSatelliteView &&
          isLocating == other.isLocating &&
          isSubmitting == other.isSubmitting &&
          mapImageUrl == other.mapImageUrl &&
          latitude == other.latitude &&
          longitude == other.longitude;

  @override
  int get hashCode =>
      selectedLabel.hashCode ^
      selectedAddress.hashCode ^
      flat.hashCode ^
      floor.hashCode ^
      landmark.hashCode ^
      isSatelliteView.hashCode ^
      isLocating.hashCode ^
      isSubmitting.hashCode ^
      mapImageUrl.hashCode ^
      latitude.hashCode ^
      longitude.hashCode;
}

/// Strongly typed query parameter for navigation to ConfirmLocationScreen.
class ConfirmLocationQuery {
  final String? initialAddress;

  const ConfirmLocationQuery({this.initialAddress});
}
