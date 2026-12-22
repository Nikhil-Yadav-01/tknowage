// User Delivery Address Request and Response DTOs
// Matches https://api.tknowage.in/api/UserAddress/*

import '../../domain/models/saved_address.dart';

class AddressDto {
  final int? id;
  final String? addressUuid;
  final String? fullAddress;
  final String? addressLine1;
  final String? addressLine2;
  final String? city;
  final String? state;
  final String? postalCode;
  final String? country;
  final double? latitude;
  final double? longitude;
  final bool isDefault;

  const AddressDto({
    this.id,
    this.addressUuid,
    this.fullAddress,
    this.addressLine1,
    this.addressLine2,
    this.city,
    this.state,
    this.postalCode,
    this.country,
    this.latitude,
    this.longitude,
    this.isDefault = false,
  });

  factory AddressDto.fromJson(Map<String, dynamic> json) {
    final rawAddressId = json['addressId']?.toString().trim();
    return AddressDto(
      id: _parseInt(json['id'] ?? json['addressId']),
      addressUuid: (rawAddressId != null && rawAddressId.isNotEmpty)
          ? rawAddressId
          : null,
      fullAddress: json['address'] as String?,
      addressLine1: json['addressLine1'] as String?,
      addressLine2: json['addressLine2'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      postalCode: (json['postalCode'] ?? json['pincode'])?.toString(),
      country: json['country'] as String?,
      latitude: _parseDouble(json['latitude']),
      longitude: _parseDouble(json['longitude']),
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }

  static List<AddressDto> listFromResponse(dynamic data) {
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(AddressDto.fromJson)
          .toList();
    }
    if (data is Map<String, dynamic>) {
      for (final key in const ['addresses', 'items', 'data']) {
        final nested = data[key];
        if (nested is List) {
          return nested
              .whereType<Map<String, dynamic>>()
              .map(AddressDto.fromJson)
              .toList();
        }
      }
      if (data.containsKey('addressLine1') ||
          data.containsKey('address') ||
          data.containsKey('city') ||
          data.containsKey('id')) {
        return [AddressDto.fromJson(data)];
      }
    }
    return const <AddressDto>[];
  }

  factory AddressDto.fromDomain(SavedAddress model) {
    final line1 = (model.addressLine1?.trim().isNotEmpty ?? false)
        ? model.addressLine1!.trim()
        : (model.title.trim().isNotEmpty
            ? model.title.trim()
            : model.address.trim());
    return AddressDto(
      id: int.tryParse(model.id),
      addressUuid: model.addressUuid,
      fullAddress: model.address.trim().isNotEmpty ? model.address.trim() : null,
      addressLine1: line1,
      addressLine2: model.addressLine2 != null
          ? model.addressLine2!.trim()
          : (model.addressLine1 == null &&
                  model.address.trim().isNotEmpty &&
                  model.address.trim() != line1
              ? model.address.trim()
              : ''),
      city: model.city?.trim().isNotEmpty == true ? model.city!.trim() : null,
      state:
          model.state?.trim().isNotEmpty == true ? model.state!.trim() : null,
      postalCode: model.postalCode?.trim().isNotEmpty == true
          ? model.postalCode!.trim()
          : null,
      country: model.country?.trim().isNotEmpty == true
          ? model.country!.trim()
          : null,
      latitude: model.latitude,
      longitude: model.longitude,
      isDefault: model.isDefault,
    );
  }

  SavedAddress toDomain({String distance = 'Distance unavailable'}) {
    final cleanFull = fullAddress?.trim() ?? '';
    final cleanLine1 = addressLine1?.trim() ?? '';
    final primary = cleanLine1.isNotEmpty
        ? cleanLine1
        : (cleanFull.isNotEmpty
            ? cleanFull
            : ((city?.trim() ?? '').isNotEmpty
                ? city!.trim()
                : 'Saved Address'));
    final resolvedLine1 = cleanLine1.isNotEmpty
        ? cleanLine1
        : (cleanFull.isNotEmpty ? cleanFull : null);

    return SavedAddress(
      id: id?.toString() ?? '',
      addressUuid: addressUuid,
      title: primary,
      address: cleanFull.isNotEmpty ? cleanFull : primary,
      distance: distance,
      type: AddressType.other,
      isDefault: isDefault,
      addressLine1: resolvedLine1,
      addressLine2: addressLine2,
      city: city,
      state: state,
      postalCode: postalCode,
      country: country,
      latitude: latitude,
      longitude: longitude,
    );
  }

  Map<String, dynamic> toJson() => {
    if (addressLine1 != null) 'addressLine1': addressLine1,
    'addressLine2': addressLine2 ?? '',
    if (city != null) 'city': city,
    if (state != null) 'state': state,
    if (postalCode != null) 'postalCode': postalCode,
    if (country != null) 'country': country,
    if (latitude != null) 'latitude': latitude,
    if (longitude != null) 'longitude': longitude,
    'isDefault': isDefault,
  };

  static int? _parseInt(dynamic raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    if (raw is String) return int.tryParse(raw.trim());
    return null;
  }

  static double? _parseDouble(dynamic raw) {
    if (raw is num) return raw.toDouble();
    if (raw is String) return double.tryParse(raw.trim());
    return null;
  }
}
