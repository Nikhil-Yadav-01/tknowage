import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/utils/context_extensions.dart';

class MyBooksGlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool dashedBorder;

  const MyBooksGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.dashedBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    final themeColors = context.appThemeColors;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: themeColors.glassSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: themeColors.cardBorder,
              width: dashedBorder ? 1.5 : 1,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 16,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class MyBooksBookImage extends StatelessWidget {
  final String imageUrl;
  final double width;
  final double height;

  const MyBooksBookImage({
    super.key,
    required this.imageUrl,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final resolvedUrl = ApiEndpoints.resolveMediaUrl(imageUrl);

    return ClipRRect(
      borderRadius: BorderRadius.circular(11),
      child: SizedBox(
        width: width,
        height: height,
        child: resolvedUrl.isEmpty
            ? ColoredBox(
                color: colors.surfaceContainer,
                child: Center(
                  child: Icon(Icons.menu_book_rounded, color: colors.primary),
                ),
              )
            : Image.network(
                resolvedUrl,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;

                  return ColoredBox(
                    color: colors.surfaceContainer,
                    child: Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.primary,
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return ColoredBox(
                    color: colors.surfaceContainer,
                    child: Center(
                      child: Icon(Icons.menu_book_rounded, color: colors.primary),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
