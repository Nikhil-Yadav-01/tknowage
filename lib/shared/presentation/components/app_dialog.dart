import 'package:flutter/material.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/utils/context_extensions.dart';

/// Semantic accent tones for [AppDialog].
enum AppDialogTone { info, success, warning, destructive }

/// Action button descriptor rendered inside [AppDialog].
class AppDialogAction {
  final String label;
  final VoidCallback? onPressed;
  final bool isPrimary;
  final bool isDestructive;

  const AppDialogAction({
    required this.label,
    required this.onPressed,
    this.isPrimary = false,
    this.isDestructive = false,
  });
}

/// Reusable, theme-aware T9A modal dialog with a tinted header halo,
/// optional highlighted summary box, and rounded action buttons.
class AppDialog extends StatelessWidget {
  final IconData icon;
  final AppDialogTone tone;
  final String title;
  final String? message;
  final Widget? highlightContent;
  final Widget? content;
  final List<AppDialogAction> actions;
  final bool showCloseButton;
  final double maxWidth;

  const AppDialog({
    super.key,
    required this.icon,
    required this.title,
    this.tone = AppDialogTone.info,
    this.message,
    this.highlightContent,
    this.content,
    this.actions = const [],
    this.showCloseButton = false,
    this.maxWidth = 400,
  });

  Color _foregroundOn(Color bg) =>
      ThemeData.estimateBrightnessForColor(bg) == Brightness.dark
          ? Colors.white
          : AppColors.onPrimaryDarkMode;

  Color _accentColor(ColorScheme colors) {
    switch (tone) {
      case AppDialogTone.info:
        return colors.primary;
      case AppDialogTone.success:
        return AppColors.success;
      case AppDialogTone.warning:
        return AppColors.warning;
      case AppDialogTone.destructive:
        return colors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = _accentColor(colors);

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: 0.35),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.16),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
              BoxShadow(
                color: accent.withValues(alpha: 0.10),
                blurRadius: 18,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(23),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHeader(context, colors, accent),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 2, 22, 22),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: colors.onSurface,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),
                        if (message != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            message!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 14,
                              height: 1.5,
                            ),
                          ),
                        ],
                        if (highlightContent != null) ...[
                          const SizedBox(height: 16),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: colors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: colors.outlineVariant.withValues(alpha: 0.25),
                              ),
                            ),
                            child: highlightContent,
                          ),
                        ],
                        if (content != null) ...[
                          const SizedBox(height: 16),
                          content!,
                        ],
                        if (actions.isNotEmpty) ...[
                          const SizedBox(height: 22),
                          _buildActions(colors, accent),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    ColorScheme colors,
    Color accent,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accent.withValues(alpha: 0.14),
            accent.withValues(alpha: 0.03),
            colors.surface,
          ],
        ),
      ),
      child: SizedBox(
        width: double.infinity,
        child: Stack(
          alignment: Alignment.center,
          children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: 0.14),
            ),
            child: Center(
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accent,
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.28),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(icon, color: _foregroundOn(accent), size: 22),
              ),
            ),
          ),
          if (showCloseButton)
            Positioned(
              top: -6,
              right: -2,
              child: IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).maybePop(),
                icon: Icon(
                  Icons.close_rounded,
                  size: 20,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
        ],
        ),
      ),
    );
  }

  Widget _buildActions(ColorScheme colors, Color accent) {
    if (actions.length == 2) {
      return Row(
        children: [
          Expanded(child: _buildActionButton(actions[0], colors, accent)),
          const SizedBox(width: 10),
          Expanded(child: _buildActionButton(actions[1], colors, accent)),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < actions.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          _buildActionButton(actions[i], colors, accent),
        ],
      ],
    );
  }

  Widget _buildActionButton(
    AppDialogAction action,
    ColorScheme colors,
    Color accent,
  ) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    if (action.isPrimary) {
      final bg = action.isDestructive || tone == AppDialogTone.destructive
          ? colors.error
          : accent;
      return SizedBox(
        height: 46,
        child: FilledButton(
          onPressed: action.onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: bg,
            foregroundColor: _foregroundOn(bg),
            shape: shape,
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
          child: Text(
            action.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      );
    }
    return SizedBox(
      height: 46,
      child: OutlinedButton(
        onPressed: action.onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.onSurfaceVariant,
          side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.6)),
          shape: shape,
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        child: Text(
          action.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
