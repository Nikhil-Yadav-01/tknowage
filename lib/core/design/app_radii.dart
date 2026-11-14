import 'package:flutter/material.dart';

/// Centralized Border Radius Tokens
class AppRadii {
  AppRadii._();

  // Double Values
  static const double r4 = 4.0;
  static const double r8 = 8.0;
  static const double r12 = 12.0;
  static const double r14 = 14.0;
  static const double r16 = 16.0;
  static const double r20 = 20.0;
  static const double r22 = 22.0;
  static const double r24 = 24.0;
  static const double r26 = 26.0;
  static const double r30 = 30.0;
  static const double r32 = 32.0;
  static const double circle = 999.0;

  // Radius Objects
  static const Radius rad4 = Radius.circular(r4);
  static const Radius rad8 = Radius.circular(r8);
  static const Radius rad12 = Radius.circular(r12);
  static const Radius rad14 = Radius.circular(r14);
  static const Radius rad16 = Radius.circular(r16);
  static const Radius rad20 = Radius.circular(r20);
  static const Radius rad22 = Radius.circular(r22);
  static const Radius rad24 = Radius.circular(r24);
  static const Radius rad30 = Radius.circular(r30);
  static const Radius rad32 = Radius.circular(r32);

  // BorderRadius Presets
  static final BorderRadius small = BorderRadius.circular(r8);
  static final BorderRadius medium = BorderRadius.circular(r12);
  static final BorderRadius input = BorderRadius.circular(r14);
  static final BorderRadius large = BorderRadius.circular(r16);
  static final BorderRadius card = BorderRadius.circular(r20);
  static final BorderRadius navBar = BorderRadius.circular(r22);
  static final BorderRadius xLarge = BorderRadius.circular(r24);
  static final BorderRadius banner = BorderRadius.circular(r26);
  static final BorderRadius buttonPill = BorderRadius.circular(r30);
  static final BorderRadius modalGlass = BorderRadius.circular(r32);
  static final BorderRadius pill = BorderRadius.circular(circle);
}
