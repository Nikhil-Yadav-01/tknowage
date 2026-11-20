import '../models/saved_address.dart';

/// Abstract contract for managing user saved delivery and pickup addresses.
abstract class AddressRepository {
  /// Fetches the user's saved addresses.
  Future<List<SavedAddress>> getSavedAddresses();

  /// Adds a new address to the user's account.
  Future<SavedAddress> addAddress(SavedAddress address);

  /// Updates an existing address.
  Future<SavedAddress> updateAddress(SavedAddress address);

  /// Deletes an address by its identifier.
  Future<void> deleteAddress(String addressId);

  /// Performs simulated reverse geocoding for geographic coordinates.
  Future<String> reverseGeocodeLocation({double? latitude, double? longitude});

  /// Validates an address payload before persisting or returning.
  Future<bool> validateAddressPayload(Map<String, String> payload);
}
