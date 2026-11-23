import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import 'home_models.dart';

class HomeDashboardSection extends StatelessWidget {
  final List<DashboardItem> items;

  const HomeDashboardSection({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: SizedBox(
        height: 120,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          scrollDirection: Axis.horizontal,
          itemCount: items.length,
          separatorBuilder: (context, index) {
            return const SizedBox(width: 14);
          },
          itemBuilder: (context, index) {
            return GlassDashboardCard(item: items[index]);
          },
        ),
      ),
    );
  }
}

class GlassDashboardCard extends StatelessWidget {
  final DashboardItem item;

  const GlassDashboardCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final appThemeColors = context.appThemeColors;

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: 145,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: appThemeColors.glassSurface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: appThemeColors.cardBorder),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                item.value,
                style: TextStyle(
                  color: _getItemColor(context, item.type),
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getItemColor(BuildContext context, DashboardItemType type) {
    final colors = context.colors;
    switch (type) {
      case DashboardItemType.rented:
        return colors.primary;
      case DashboardItemType.active:
        return colors.secondary;
      case DashboardItemType.listed:
        return colors.tertiary;
      case DashboardItemType.earnings:
        return colors.primary;
    }
  }
}
