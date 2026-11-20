import 'package:flutter/material.dart';

import 'models/saved_address.dart';

export 'models/saved_address.dart';

/// Presentation-layer UI icon helper for [SavedAddress].
extension SavedAddressUiExtension on SavedAddress {
  IconData get icon {
    switch (type) {
      case AddressType.home:
        return Icons.home_rounded;
      case AddressType.work:
        return Icons.work_rounded;
      case AddressType.other:
        if (title.toLowerCase().contains('cafe') ||
            title.toLowerCase().contains('coffee')) {
          return Icons.favorite_rounded;
        }
        return Icons.location_on_rounded;
    }
  }
}
