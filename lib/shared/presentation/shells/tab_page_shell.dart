import 'dart:ui';

import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';

/// Centralized T9A Root Tab Screen Shell.
///
/// Designed for primary tabs hosted in the main navigation screen
/// (Home, Explore, My Books, Wallet, Profile).
class TabPageShell extends StatelessWidget {
  final String? title;
  final Widget? titleWidget;
  final Widget? leading;
  final List<Widget>? actions;
  final Widget? headerBottom;
  final bool showHeader;
  final double headerHeight;

  final Widget body;
  final bool hasOwnScroll;
  final double maxWidth;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;

  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final RefreshCallback? onRefresh;

  const TabPageShell({
    super.key,
    this.title,
    this.titleWidget,
    this.leading,
    this.actions,
    this.headerBottom,
    this.showHeader = true,
    this.headerHeight = 68.0,
    required this.body,
    this.hasOwnScroll = false,
    this.maxWidth = 1200,
    this.padding = const EdgeInsets.only(bottom: 32),
    this.backgroundColor,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBg = backgroundColor ?? AppColors.backgroundLight;

    Widget content = hasOwnScroll
        ? body
        : SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: padding,
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: body,
              ),
            ),
          );

    if (onRefresh != null) {
      content = RefreshIndicator(
        onRefresh: onRefresh!,
        color: AppColors.primary,
        child: content,
      );
    }

    return Scaffold(
      backgroundColor: effectiveBg,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxHeight < 70) {
              return const SizedBox.shrink();
            }
            return Column(
              children: [
                if (showHeader) _buildTopBar(context),
                Expanded(child: content),
              ],
            );
          },
        ),
      ),
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 14,
          sigmaY: 14,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.80),
            border: const Border(
              bottom: BorderSide(
                color: Color(0x2EBDC8D1),
              ),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 12,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: headerHeight,
                child: Row(
                  children: [
                    if (leading != null) ...[
                      leading!,
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: titleWidget ??
                          (title != null
                              ? Text(
                                  title!,
                                  style: AppTypography.screenTitle.copyWith(
                                    fontSize: 23,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.4,
                                    color: AppColors.primary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                )
                              : const SizedBox()),
                    ),
                    ...?actions,
                  ],
                ),
              ),
              ?headerBottom,
            ],
          ),
        ),
      ),
    );
  }
}
