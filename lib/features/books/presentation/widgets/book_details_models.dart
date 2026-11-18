import 'package:flutter/material.dart';
import '../../domain/models/book_availability_location.dart';

export '../../domain/models/book_availability_location.dart';
export '../../domain/models/book_details.dart';
export '../../domain/models/book_review.dart';

class AvailabilityItem {
  final String name;
  final String distance;
  final IconData icon;

  const AvailabilityItem({
    required this.name,
    required this.distance,
    required this.icon,
  });
}

extension BookAvailabilityLocationX on BookAvailabilityLocation {
  AvailabilityItem toAvailabilityItem() {
    IconData icon;
    switch (type.toLowerCase()) {
      case 'cafe':
        icon = Icons.local_cafe_outlined;
      case 'library':
        icon = Icons.local_library_outlined;
      case 'store':
      default:
        icon = Icons.coffee_outlined;
    }
    return AvailabilityItem(
      name: name,
      distance: distance,
      icon: icon,
    );
  }
}

enum BookAction { cart, buy, rent }

