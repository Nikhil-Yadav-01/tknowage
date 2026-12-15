import 'dart:ui';

import 'package:flutter/material.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/design/app_sizes.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../components/ambient_top_glow.dart';

/// Centralized T9A Subpage / Detail / Form Shell.
///
/// Provides a consistent frosted glass top bar, centered responsive maxWidth constraints,
/// and an optional sticky frosted bottom action bar.
class FullPageShell extends StatelessWidget {
  final String? title;
  final Widget? titleWidget;
  final String? subtitle;
  final Widget? leading;
  final bool showBackButton;
  final VoidCallback? onBack;
  final List<Widget>? actions;
  final PreferredSizeWidget? headerBottom;
  final bool showHeader;

  final Widget body;
  final bool hasOwnScroll;
  final ScrollController? scrollController;
  final double maxWidth;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;

  final Widget? bottomActionBar;
  final bool animateBottomBar;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final Widget? overlay;
  final bool? resizeToAvoidBottomInset;
  final RefreshCallback? onRefresh;

  const FullPageShell({
    super.key,
    this.title,
    this.titleWidget,
    this.subtitle,
    this.leading,
    this.showBackButton = true,
    this.onBack,
    this.actions,
    this.headerBottom,
    this.showHeader = true,
    required this.body,
    this.hasOwnScroll = false,
    this.scrollController,
    this.maxWidth = 850,
    this.padding = const EdgeInsets.fromLTRB(20, 16, 20, 32),
    this.backgroundColor,
    this.bottomActionBar,
    this.animateBottomBar = false,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.overlay,
    this.resizeToAvoidBottomInset,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBg =
        backgroundColor ?? context.theme.scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: effectiveBg,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AmbientTopGlow(),
          SafeArea(
            bottom: false,
            child: Stack(
              fit: StackFit.expand,
              children: [
                LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxHeight < 70) {
                  return const SizedBox.shrink();
                }

                Widget scrollableContent = hasOwnScroll
                    ? body
                    : SingleChildScrollView(
                        controller: scrollController,
                        physics: onRefresh != null
                            ? const AlwaysScrollableScrollPhysics()
                            : null,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: padding,
                        child: Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: maxWidth,
                            ),
                            child: body,
                          ),
                        ),
                      );

                if (onRefresh != null) {
                  scrollableContent = RefreshIndicator(
                    onRefresh: onRefresh!,
                    color: context.colors.primary,
                    child: scrollableContent,
                  );
                }

                return Column(
                  children: [
                    if (showHeader) _buildTopAppBar(context),
                    Expanded(child: scrollableContent),
                  ],
                );
              },
            ),
            ?overlay,
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar:
          bottomNavigationBar ?? _buildBottomActionBar(context),
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
    );
  }

  Widget _buildTopAppBar(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            color: context.colors.surface.withValues(alpha: 0.82),
            border: Border(
              bottom: BorderSide(
                color: context.colors.outlineVariant.withAlpha(60),
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: context.theme.brightness == Brightness.dark
                    ? Colors.black26
                    : const Color(0x0A000000),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                toolbarHeight: AppSizes.appBarHeight,
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                leading: leading ?? _buildLeading(context),
                titleSpacing: showBackButton ? 0 : 20,
                title:
                    titleWidget ??
                    (title != null
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                title!,
                                style: AppTypography.screenTitle.copyWith(
                                  color: context.colors.primary,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (subtitle != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  subtitle!,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: context.colors.onSurfaceVariant,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ],
                          )
                        : null),
                actions: actions != null
                    ? [...actions!, const SizedBox(width: 8)]
                    : null,
              ),
              ?headerBottom,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLeading(BuildContext context) {
    if (!showBackButton) return const SizedBox();

    return IconButton(
      onPressed: () {
        if (onBack != null) {
          onBack!();
        } else {
          AppNavigator.maybePop(context);
        }
      },
      icon: Icon(Icons.arrow_back_rounded, color: context.colors.primary),
    );
  }

  Widget? _buildBottomActionBar(BuildContext context) {
    if (bottomActionBar == null && !animateBottomBar) return null;

    final Widget bar = bottomActionBar == null
        ? const SizedBox.shrink()
        : ClipRect(
            key: const ValueKey('full-page-bottom-action-bar'),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: SafeArea(
                top: false,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  decoration: BoxDecoration(
                    color: context.colors.surface.withValues(alpha: 0.94),
                    border: Border(
                      top: BorderSide(
                        color: context.colors.outlineVariant.withAlpha(60),
                      ),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: context.theme.brightness == Brightness.dark
                            ? Colors.black26
                            : const Color(0x0D000000),
                        blurRadius: 20,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Center(
                    heightFactor: 1.0,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxWidth),
                      child: bottomActionBar!,
                    ),
                  ),
                ),
              ),
            ),
          );

    if (!animateBottomBar) return bar;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) => SizeTransition(
        sizeFactor: animation,
        alignment: Alignment.topCenter,
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: bar,
    );
  }
}
