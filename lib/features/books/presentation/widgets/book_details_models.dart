import 'package:flutter/material.dart';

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

enum BookAction { cart, buy, rent }
