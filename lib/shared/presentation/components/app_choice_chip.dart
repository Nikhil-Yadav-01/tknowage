import 'package:flutter/material.dart';
import '../../../core/utils/context_extensions.dart';

/// Style variants supported by [AppChoiceChip].
enum AppChipVariant {
  /// Solid primary fill on selection, soft surface container unselected.
  filled,

  /// Elevated card surface on selection, soft surface container unselected.
  elevated,

  /// Tonal container fill on selection.
  tonal,
}

/// Sizing options for [AppChoiceChip].
enum AppChipSize {
  /// Compact height (36px), 12px text.
  small,

  /// Standard touch-friendly height (44px), 13.5px text.
  medium,
}

/// A unified, reusable choice chip adhering to the T9A design system.
///
/// Provides consistent pill curvature, elevation, touch targets, and typography
/// across the Explore, My Books, and filter interfaces.
class AppChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final Widget? icon;
  final Widget? badge;
  final AppChipVariant variant;
  final AppChipSize size;

  const AppChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    this.onSelected,
    this.icon,
    this.badge,
    this.variant = AppChipVariant.filled,
    this.size = AppChipSize.medium,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final Color selectedBgColor;
    final Color selectedTextColor;
    final BorderSide side;
    final double elevation;

    switch (variant) {
      case AppChipVariant.filled:
        selectedBgColor = colors.primary;
        selectedTextColor = colors.onPrimary;
        side = selected
            ? BorderSide(color: colors.primary, width: 1)
            : BorderSide(color: colors.outlineVariant.withAlpha(70), width: 1);
        elevation = selected ? 1.0 : 0.0;
        break;
      case AppChipVariant.elevated:
        selectedBgColor = colors.surface;
        selectedTextColor = colors.primary;
        side = BorderSide(
          color: selected ? colors.primaryContainer : colors.outlineVariant.withAlpha(50),
          width: 1,
        );
        elevation = selected ? 2.0 : 0.0;
        break;
      case AppChipVariant.tonal:
        selectedBgColor = colors.primaryContainer;
        selectedTextColor = colors.onPrimaryContainer;
        side = BorderSide(
          color: selected ? colors.primary.withAlpha(50) : colors.outlineVariant.withAlpha(50),
          width: 1,
        );
        elevation = 0.0;
        break;
    }

    final double fontSize = size == AppChipSize.small ? 12.0 : 13.5;
    final EdgeInsetsGeometry padding = size == AppChipSize.small
        ? const EdgeInsets.symmetric(horizontal: 10, vertical: 6)
        : const EdgeInsets.symmetric(horizontal: 14, vertical: 8);

    Widget labelWidget = Text(
      label,
      style: TextStyle(
        color: selected ? selectedTextColor : colors.onSurfaceVariant,
        fontSize: fontSize,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
    );

    if (badge != null) {
      labelWidget = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          labelWidget,
          const SizedBox(width: 6),
          badge!,
        ],
      );
    }

    return ChoiceChip(
      label: labelWidget,
      selected: selected,
      onSelected: onSelected,
      avatar: icon,
      showCheckmark: false,
      selectedColor: selectedBgColor,
      backgroundColor: colors.surfaceContainerLow,
      elevation: elevation,
      pressElevation: 1.0,
      side: side,
      padding: padding,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
      ),
    );
  }
}

/// A horizontally scrollable chip bar for generic collections of items.
///
/// Automatically handles list separation, touch height, active state matching,
/// and smooth horizontal scrolling with consistent padding.
class AppChipBar<T> extends StatelessWidget {
  final List<T> items;
  final T selectedItem;
  final String Function(T) labelBuilder;
  final ValueChanged<T> onSelected;
  final Widget Function(T)? iconBuilder;
  final Widget Function(T)? badgeBuilder;
  final EdgeInsetsGeometry padding;
  final double spacing;
  final double height;
  final AppChipVariant variant;
  final AppChipSize size;

  const AppChipBar({
    super.key,
    required this.items,
    required this.selectedItem,
    required this.labelBuilder,
    required this.onSelected,
    this.iconBuilder,
    this.badgeBuilder,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.spacing = 8.0,
    this.height = 46.0,
    this.variant = AppChipVariant.filled,
    this.size = AppChipSize.medium,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: height,
      child: ListView.separated(
        padding: padding,
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, _) => SizedBox(width: spacing),
        itemBuilder: (context, index) {
          final item = items[index];
          final bool selected = item == selectedItem;

          return AppChoiceChip(
            label: labelBuilder(item),
            selected: selected,
            icon: iconBuilder?.call(item),
            badge: badgeBuilder?.call(item),
            variant: variant,
            size: size,
            onSelected: (_) => onSelected(item),
          );
        },
      ),
    );
  }
}
