import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../core/design/app_colors.dart';

/// Semantic types for [AppSnackBar]
enum AppSnackBarType {
  success,
  error,
  warning,
  info,
}

/// A modern, glassmorphic floating snackbar capsule featuring a running
/// depleting progress bar at the bottom border.
class AppSnackBarWidget extends StatefulWidget {
  final String message;
  final String? title;
  final AppSnackBarType type;
  final Duration duration;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? customIcon;
  final bool showProgressBar;

  const AppSnackBarWidget({
    super.key,
    required this.message,
    this.title,
    this.type = AppSnackBarType.info,
    this.duration = const Duration(seconds: 4),
    this.actionLabel,
    this.onAction,
    this.customIcon,
    this.showProgressBar = true,
  });

  @override
  State<AppSnackBarWidget> createState() => _AppSnackBarWidgetState();
}

class _AppSnackBarWidgetState extends State<AppSnackBarWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getAccentColor(bool isDark) {
    switch (widget.type) {
      case AppSnackBarType.success:
        return isDark ? const Color(0xFF4ADE80) : AppColors.success;
      case AppSnackBarType.error:
        return isDark ? AppColors.errorDarkMode : AppColors.error;
      case AppSnackBarType.warning:
        return isDark ? AppColors.warning : const Color(0xFFB45309);
      case AppSnackBarType.info:
        return isDark ? AppColors.primaryDarkMode : AppColors.primary;
    }
  }

  IconData _getIconData() {
    if (widget.customIcon != null) return widget.customIcon!;
    switch (widget.type) {
      case AppSnackBarType.success:
        return Icons.check_circle_rounded;
      case AppSnackBarType.error:
        return Icons.error_outline_rounded;
      case AppSnackBarType.warning:
        return Icons.warning_amber_rounded;
      case AppSnackBarType.info:
        return Icons.info_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = _getAccentColor(isDark);
    final iconData = _getIconData();
    final hasTitle = widget.title != null && widget.title!.isNotEmpty;

    final surfaceColor = (isDark
            ? AppColors.surfaceContainerDark
            : AppColors.surfaceLight)
        .withValues(alpha: 0.96);

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.35),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
              BoxShadow(
                color: accentColor.withValues(alpha: 0.15),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: accentColor.withValues(alpha: 0.28),
                          width: 1.2,
                        ),
                      ),
                      child: Icon(
                        iconData,
                        color: accentColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (widget.title != null &&
                              widget.title!.isNotEmpty) ...[
                            Text(
                              widget.title!,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? AppColors.textPrimaryDark
                                    : AppColors.textPrimaryLight,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                          ],
                          Text(
                            widget.message,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight:
                                  hasTitle ? FontWeight.w400 : FontWeight.w500,
                              color: hasTitle
                                  ? (isDark
                                      ? const Color(0xFFCBD5E1)
                                      : AppColors.textSecondaryLight)
                                  : (isDark
                                      ? AppColors.textPrimaryDark
                                      : AppColors.textPrimaryLight),
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (widget.actionLabel != null &&
                        widget.onAction != null) ...[
                      const SizedBox(width: 8),
                      TextButton(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          foregroundColor: accentColor,
                        ),
                        onPressed: () {
                          AppSnackBar.hide(context);
                          widget.onAction?.call();
                        },
                        child: Text(
                          widget.actionLabel!.toUpperCase(),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                            color: accentColor,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (widget.showProgressBar)
                Container(
                  height: 2.5,
                  width: double.infinity,
                  color: accentColor.withValues(alpha: 0.15),
                  alignment: Alignment.centerLeft,
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      return FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor:
                            (1.0 - _controller.value).clamp(0.0, 1.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: accentColor,
                            borderRadius: BorderRadius.circular(1.5),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Central controller for presenting [AppSnackBarWidget]
class AppSnackBar {
  AppSnackBar._();

  static void show(
    BuildContext context, {
    required String message,
    String? title,
    AppSnackBarType type = AppSnackBarType.info,
    Duration duration = const Duration(seconds: 4),
    String? actionLabel,
    VoidCallback? onAction,
    IconData? customIcon,
    bool showProgressBar = true,
    bool clearQueue = true,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    if (clearQueue) {
      messenger.clearSnackBars();
    }

    messenger.showSnackBar(
      SnackBar(
        content: AppSnackBarWidget(
          message: message,
          title: title,
          type: type,
          duration: duration,
          actionLabel: actionLabel,
          onAction: onAction,
          customIcon: customIcon,
          showProgressBar: showProgressBar,
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        duration: duration,
        dismissDirection: DismissDirection.horizontal,
      ),
    );
  }

  static void showSuccess(
    BuildContext context, {
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 4),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    show(
      context,
      message: message,
      title: title,
      type: AppSnackBarType.success,
      duration: duration,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  static void showError(
    BuildContext context, {
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 4),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    show(
      context,
      message: message,
      title: title,
      type: AppSnackBarType.error,
      duration: duration,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  static void showWarning(
    BuildContext context, {
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 4),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    show(
      context,
      message: message,
      title: title,
      type: AppSnackBarType.warning,
      duration: duration,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  static void showInfo(
    BuildContext context, {
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 4),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    show(
      context,
      message: message,
      title: title,
      type: AppSnackBarType.info,
      duration: duration,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  static void hide(BuildContext context) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }
}
