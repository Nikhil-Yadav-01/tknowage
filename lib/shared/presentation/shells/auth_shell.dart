import 'package:flutter/material.dart';
import '../../../core/design/app_sizes.dart';
import '../../../core/utils/context_extensions.dart';
import '../components/ambient_glow.dart';

/// Centralized T9A Authentication & Onboarding Shell.
///
/// Features ambient glow orbs in corners, responsive vertical centering,
/// and a centered card layout constrained to 440px.
class AuthShell extends StatelessWidget {
  final Widget child;
  final Widget? header;
  final Widget? brandWidget;
  final Widget? footer;
  final Widget? overlay;
  final bool showGlow;
  final double maxWidth;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;

  const AuthShell({
    super.key,
    required this.child,
    this.header,
    this.brandWidget,
    this.footer,
    this.overlay,
    this.showGlow = true,
    this.maxWidth = AppSizes.authCardMaxWidth,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBg =
        backgroundColor ?? context.theme.scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: effectiveBg,
      body: Stack(
        children: [
          // Background ambient glows
          if (showGlow) ...[
            const Positioned(
              top: -180,
              left: -180,
              child: AmbientGlow(size: 600),
            ),
            const Positioned(
              right: -180,
              bottom: -180,
              child: AmbientGlow(size: 600),
            ),
          ],

          // Main scrollable content
          SafeArea(
            child: Column(
              children: [
                ?header,
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: padding,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight > 64
                                ? constraints.maxHeight - 64
                                : constraints.maxHeight,
                          ),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: maxWidth),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (brandWidget != null) ...[
                                    brandWidget!,
                                    const SizedBox(height: 32),
                                  ],
                                  child,
                                  if (footer != null) ...[
                                    const SizedBox(height: 28),
                                    footer!,
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Optional top overlay (e.g. success checkmark)
          ?overlay,
        ],
      ),
    );
  }
}
