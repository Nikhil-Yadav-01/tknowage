import 'dart:ui';

import 'package:flutter/material.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/design/app_sizes.dart';
import '../../../core/utils/context_extensions.dart';
import '../components/ambient_top_glow.dart';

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
    this.headerHeight = AppSizes.appBarHeight,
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
    final effectiveBg =
        backgroundColor ?? context.theme.scaffoldBackgroundColor;

    Widget content = hasOwnScroll
        ? body
        : SingleChildScrollView(
            physics: onRefresh != null
                ? const AlwaysScrollableScrollPhysics()
                : null,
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
        color: context.colors.primary,
        child: content,
      );
    }

    return Scaffold(
      backgroundColor: effectiveBg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AmbientTopGlow(),
          SafeArea(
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
        ],
      ),
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: context.colors.surface.withValues(alpha: 0.80),
            border: Border(
              bottom: BorderSide(
                color: context.colors.outlineVariant.withAlpha(60),
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: context.theme.brightness == Brightness.dark
                    ? Colors.black26
                    : const Color(0x0D000000),
                blurRadius: 12,
                offset: const Offset(0, 3),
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
                      child:
                          titleWidget ??
                          (title != null
                              ? Text(
                                  title!,
                                  style: AppTypography.screenTitle.copyWith(
                                    fontSize: 23,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.4,
                                    color: context.colors.primary,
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
