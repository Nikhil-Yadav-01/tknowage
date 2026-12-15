import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';

class ProfileSettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const ProfileSettingsSection({
    super.key,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final themeColors = context.appThemeColors;
    final isDark = context.theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: themeColors.cardBorder),
        boxShadow: isDark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x0D000000),
                  blurRadius: 16,
                  offset: Offset(0, 5),
                ),
              ],
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(18, 13, 18, 11),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: themeColors.hairlineDivider),
              ),
            ),
            child: Text(
              title.toUpperCase(),
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 10,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          ...List<Widget>.generate(children.length, (index) {
            return Column(
              children: [
                children[index],
                if (index != children.length - 1)
                  Divider(
                    height: 1,
                    indent: 70,
                    color: themeColors.hairlineDivider,
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class ProfileSettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final IconData? subtitleIcon;
  final VoidCallback onTap;
  final bool destructive;
  final bool neutralIcon;
  final bool showTrailing;
  final bool highlightSubtitle;

  const ProfileSettingsTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.subtitleIcon,
    this.destructive = false,
    this.neutralIcon = false,
    this.showTrailing = true,
    this.highlightSubtitle = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final Color foregroundColor = destructive ? colors.error : colors.onSurface;
    final Color subtitleFg =
        highlightSubtitle ? colors.primary : colors.onSurfaceVariant;

    final Color iconColor = destructive
        ? colors.error
        : neutralIcon
            ? colors.onSurfaceVariant
            : colors.primary;

    final Color iconBackground = destructive
        ? colors.error.withValues(alpha: 0.14)
        : neutralIcon
            ? colors.surfaceContainerHigh
            : colors.primary.withValues(alpha: 0.12);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: foregroundColor,
                        fontSize: 14,
                        fontWeight: destructive
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          if (subtitleIcon != null) ...[
                            Icon(subtitleIcon, color: subtitleFg, size: 13),
                            const SizedBox(width: 4),
                          ],
                          Expanded(
                            child: Text(
                              subtitle!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: subtitleFg,
                                fontSize: 11,
                                fontWeight: highlightSubtitle
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (showTrailing)
                Icon(
                  Icons.chevron_right_rounded,
                  color: colors.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
