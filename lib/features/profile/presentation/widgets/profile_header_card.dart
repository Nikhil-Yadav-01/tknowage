import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/presentation/components/app_cached_network_image.dart';

class ProfileHeaderCard extends StatelessWidget {
  final String profileImage;
  final String name;
  final String membershipStatus;
  final String roleName;
  final String mobile;
  final VoidCallback onEditProfile;

  const ProfileHeaderCard({
    super.key,
    this.profileImage = '',
    required this.name,
    required this.membershipStatus,
    this.roleName = '',
    this.mobile = '',
    required this.onEditProfile,
  });

  bool get _hasPaidMembership {
    final normalized = membershipStatus.trim().toLowerCase();
    if (normalized.isEmpty) return false;
    return normalized != 'free' &&
        normalized != 'free plan' &&
        normalized != 'free reader' &&
        normalized != 'member' &&
        normalized != 'guest';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.theme.brightness == Brightness.dark;
    final placeholder = ColoredBox(
      color: isDark ? colors.surfaceContainerHigh : colors.surfaceContainer,
      child: Icon(
        Icons.person_rounded,
        color: colors.primary,
        size: 54,
      ),
    );

    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 120,
              height: 120,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: colors.surface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark
                      ? colors.primary.withValues(alpha: 0.48)
                      : colors.primaryContainer,
                  width: 3.5,
                ),
                boxShadow: [
                  if (isDark)
                    BoxShadow(
                      color: colors.primary.withValues(alpha: 0.24),
                      blurRadius: 34,
                      spreadRadius: 2,
                    ),
                  const BoxShadow(
                    color: Color(0x28000000),
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onEditProfile,
                  child: profileImage.trim().isNotEmpty
                      ? AppCachedNetworkImage(
                          imageUrl: profileImage,
                          placeholderColor: colors.surfaceContainer,
                          fallbackBuilder: (_) => placeholder,
                        )
                      : placeholder,
                ),
              ),
            ),
            Positioned(
              right: -4,
              top: -4,
              child: Material(
                color: colors.surface,
                shape: const CircleBorder(),
                elevation: 4,
                child: InkWell(
                  onTap: onEditProfile,
                  customBorder: const CircleBorder(),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Icon(
                      Icons.edit_outlined,
                      color: colors.primary,
                      size: 19,
                    ),
                  ),
                ),
              ),
            ),
            if (_hasPaidMembership)
              Positioned(
                right: -3,
                bottom: 5,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.secondary,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: colors.surface, width: 2),
                  ),
                  child: Text(
                    'PRO',
                    style: TextStyle(
                      color: colors.onSecondary,
                      fontSize: 9,
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          name,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: colors.primary.withValues(alpha: isDark ? 0.14 : 0.10),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: colors.primary.withValues(alpha: isDark ? 0.28 : 0.16),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.verified_rounded, color: colors.primary, size: 16),
              const SizedBox(width: 5),
              Text(
                membershipStatus,
                style: TextStyle(
                  color: colors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        if (roleName.trim().isNotEmpty || mobile.trim().isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            [
              if (roleName.trim().isNotEmpty) roleName.trim(),
              if (mobile.trim().isNotEmpty) '+91 ${mobile.trim()}',
            ].join(' \u2022 '),
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}
