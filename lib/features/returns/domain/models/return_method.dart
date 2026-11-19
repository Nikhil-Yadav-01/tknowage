/// Supported return methods for returning a rented book.
enum ReturnMethod {
  cafeDrop,
  homePickup;

  String get label {
    switch (this) {
      case ReturnMethod.cafeDrop:
        return 'Drop at Café';
      case ReturnMethod.homePickup:
        return 'Home Pickup';
    }
  }
}
