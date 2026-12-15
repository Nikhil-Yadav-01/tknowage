import 'dart:ui';
import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';

class ProfileStatisticsSection extends StatelessWidget {
  final String booksRented;
  final String booksListed;
  final String earned;
  final VoidCallback? onBooksRentedTap;
  final VoidCallback? onBooksListedTap;
  final VoidCallback? onEarnedTap;

  const ProfileStatisticsSection({
    super.key,
    required this.booksRented,
    required this.booksListed,
    required this.earned,
    this.onBooksRentedTap,
    this.onBooksListedTap,
    this.onEarnedTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ProfileStatCard(
            value: booksRented,
            title: 'Books Rented',
            onTap: onBooksRentedTap,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ProfileStatCard(
            value: booksListed,
            title: 'Books Listed',
            onTap: onBooksListedTap,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ProfileStatCard(
            value: earned,
            title: 'Earned',
            onTap: onEarnedTap,
          ),
        ),
      ],
    );
  }
}

class ProfileStatCard extends StatelessWidget {
  final String value;
  final String title;
  final VoidCallback? onTap;

  const ProfileStatCard({
    super.key,
    required this.value,
    required this.title,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final themeColors = context.appThemeColors;
    final isDark = context.theme.brightness == Brightness.dark;
    final baseSurface = isDark ? colors.surface : themeColors.glassSurface;

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              height: 105,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
              decoration: BoxDecoration(
                color: baseSurface,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.alphaBlend(
                      themeColors.statCardTopHighlight,
                      baseSurface,
                    ),
                    baseSurface,
                  ],
                  stops: const [0.0, 0.45],
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: themeColors.cardBorder),
                boxShadow: isDark
                    ? null
                    : const [
                        BoxShadow(
                          color: Color(0x0D000000),
                          blurRadius: 14,
                          offset: Offset(0, 5),
                        ),
                      ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      value,
                      style: TextStyle(
                        color: colors.primary,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 10.5,
                      height: 1.25,
                      fontWeight: FontWeight.w600,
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
}
