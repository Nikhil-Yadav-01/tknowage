import 'package:flutter/material.dart';

/// Centralized Animation Durations & Curves across the T9A App.
class AppDurations {
  AppDurations._();

  // Standard Durations
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration buttonScale = Duration(milliseconds: 250);
  static const Duration tabTransition = Duration(milliseconds: 250);
  static const Duration cardFade = Duration(milliseconds: 300);
  static const Duration pageTransition = Duration(milliseconds: 450);
  static const Duration screenFade = Duration(milliseconds: 500);
  static const Duration simulatedDelay = Duration(milliseconds: 900);
  static const Duration splashFade = Duration(milliseconds: 1500);
  static const Duration splashLoading = Duration(seconds: 2);
  static const Duration splashTimer = Duration(seconds: 4);
  static const Duration splashFloating = Duration(seconds: 5);

  // Standard Curves
  static const Curve defaultCurve = Curves.easeInOut;
  static const Curve exitCurve = Curves.easeIn;
  static const Curve enterCurve = Curves.easeOut;
}
