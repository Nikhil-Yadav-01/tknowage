import 'package:flutter/material.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/design/app_sizes.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/utils/context_extensions.dart';

/// Centralized T9A Adaptive Modal Shell.
///
/// Presents as a keyboard-avoiding bottom sheet on compact screens
/// and an elevated centered dialog on tablet / desktop screens.
class ModalShell extends StatelessWidget {
  final String title;
  final Widget child;
  final List<Widget>? actions;
  final bool showCloseButton;
  final VoidCallback? onClose;
  final EdgeInsetsGeometry padding;

  const ModalShell({
    super.key,
    required this.title,
    required this.child,
    this.actions,
    this.showCloseButton = true,
    this.onClose,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 24),
  });

  /// Shows adaptive modal as bottom sheet on compact screens and dialog on medium/large screens.
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required Widget child,
    List<Widget>? actions,
    bool showCloseButton = true,
  }) {
    if (Responsive.isCompact(context)) {
      return showModalBottomSheet<T>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (sheetContext) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: ModalShell(
            title: title,
            actions: actions,
            showCloseButton: showCloseButton,
            child: child,
          ),
        ),
      );
    } else {
      return showDialog<T>(
        context: context,
        builder: (_) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: SizedBox(
            width: AppSizes.maxModalWidth,
            child: ModalShell(
              title: title,
              actions: actions,
              showCloseButton: showCloseButton,
              child: child,
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle for bottom sheet
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: colors.outlineVariant,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Title & optional close button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: AppTypography.headlineSmall.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.onSurface,
                    ),
                  ),
                ),
                if (showCloseButton)
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 22),
                    color: colors.onSurfaceVariant,
                    onPressed: () {
                      if (onClose != null) {
                        onClose!();
                      } else {
                        AppNavigator.maybePop(context);
                      }
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Content
            Flexible(child: SingleChildScrollView(child: child)),

            // Actions
            if (actions != null) ...[
              const SizedBox(height: 24),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: actions!),
            ],
          ],
        ),
      ),
    );
  }
}
