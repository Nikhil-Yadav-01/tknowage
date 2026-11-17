import 'package:flutter/material.dart';
import '../../shared/presentation/components/app_snackbar.dart';
import '../responsive/app_breakpoints.dart';
import '../responsive/responsive.dart';
import '../theme/app_theme_colors.dart';

/// BuildContext convenience extension methods
extension ContextExtensions on BuildContext {
  // Theme & Color Scheme
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
  AppThemeColors get appThemeColors =>
      Theme.of(this).extension<AppThemeColors>() ?? AppThemeColors.light;

  // Screen Dimensions
  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;
  EdgeInsets get viewPadding => MediaQuery.of(this).viewPadding;
  EdgeInsets get viewInsets => MediaQuery.of(this).viewInsets;

  // Device Window Sizes
  bool get isCompact => Responsive.isCompact(this);
  bool get isMedium => Responsive.isMedium(this);
  bool get isExpanded => Responsive.isExpanded(this);
  bool get isLarge => Responsive.isLarge(this);
  ScreenWindowSize get windowSize => Responsive.getWindowSize(screenWidth);

  /// Direct generic adaptive selector call from context
  T responsive<T>({required T compact, T? medium, T? expanded, T? large}) {
    return Responsive.responsive<T>(
      width: screenWidth,
      compact: compact,
      medium: medium,
      expanded: expanded,
      large: large,
    );
  }

  // AppSnackBar Helpers
  void showSnackBar(
    String message, {
    bool isError = false,
    Duration duration = const Duration(seconds: 4),
    String? title,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    AppSnackBar.show(
      this,
      message: message,
      title: title,
      type: isError ? AppSnackBarType.error : AppSnackBarType.info,
      duration: duration,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  void showSuccessSnackBar(
    String message, {
    String? title,
    Duration duration = const Duration(seconds: 4),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    AppSnackBar.showSuccess(
      this,
      message: message,
      title: title,
      duration: duration,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  void showErrorSnackBar(
    String message, {
    String? title,
    Duration duration = const Duration(seconds: 4),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    AppSnackBar.showError(
      this,
      message: message,
      title: title,
      duration: duration,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  void showWarningSnackBar(
    String message, {
    String? title,
    Duration duration = const Duration(seconds: 4),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    AppSnackBar.showWarning(
      this,
      message: message,
      title: title,
      duration: duration,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  void showInfoSnackBar(
    String message, {
    String? title,
    Duration duration = const Duration(seconds: 4),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    AppSnackBar.showInfo(
      this,
      message: message,
      title: title,
      duration: duration,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }
}
