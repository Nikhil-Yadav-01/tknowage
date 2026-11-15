import 'dart:ui';
import 'package:flutter/material.dart';

import '../../../../core/utils/app_formatters.dart';
import '../../../../core/utils/context_extensions.dart';

class ProfileStatisticsSection extends StatelessWidget {
  final String booksRented;
  final String booksListed;
  final String earned;

  const ProfileStatisticsSection({
    super.key,
    this.booksRented = '12',
    this.booksListed = '5',
    this.earned = '${AppFormatters.rupeeSymbol}1,240',
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ProfileStatCard(value: booksRented, title: 'Books Rented'),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ProfileStatCard(value: booksListed, title: 'Books Listed'),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ProfileStatCard(value: earned, title: 'Earned'),
        ),
      ],
    );
  }
}

class ProfileStatCard extends StatelessWidget {
  final String value;
  final String title;

  const ProfileStatCard({super.key, required this.value, required this.title});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final themeColors = context.appThemeColors;

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          height: 105,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
          decoration: BoxDecoration(
            color: themeColors.glassSurface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: themeColors.cardBorder),
            boxShadow: const [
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
                    fontSize: 21,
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
                  fontSize: 10,
                  height: 1.25,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
