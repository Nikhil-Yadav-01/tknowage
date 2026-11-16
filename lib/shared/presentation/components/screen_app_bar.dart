import 'package:flutter/material.dart';
import '../../../core/design/app_sizes.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';

/// Centralized T9A top app bar for inner screens.
class ScreenAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final VoidCallback? onBack;
  final bool showBack;
  final Color? backgroundColor;
  final double elevation;
  final PreferredSizeWidget? bottom;

  const ScreenAppBar({
    super.key,
    required this.title,
    this.actions,
    this.onBack,
    this.showBack = true,
    this.backgroundColor,
    this.elevation = 0,
    this.bottom,
  });

  @override
  Size get preferredSize => Size.fromHeight(
    AppSizes.appBarHeight + (bottom?.preferredSize.height ?? 0.0),
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final effectiveBg =
        backgroundColor ?? context.theme.scaffoldBackgroundColor;

    return AppBar(
      toolbarHeight: AppSizes.appBarHeight,
      backgroundColor: effectiveBg,
      surfaceTintColor: Colors.transparent,
      elevation: elevation,
      shadowColor: elevation > 0 ? colors.shadow.withAlpha(30) : null,
      scrolledUnderElevation: 0,
      centerTitle: false,
      leading: showBack
          ? IconButton(
              icon: Icon(Icons.arrow_back_rounded, color: colors.primary),
              onPressed: () {
                if (onBack != null) {
                  onBack!();
                } else {
                  AppNavigator.maybePop(context);
                }
              },
            )
          : null,
      title: Text(
        title,
        style: TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.bold,
          color: colors.primary,
        ),
      ),
      actions: actions,
      bottom: bottom,
    );
  }
}
