import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';

class ProfileHeaderCard extends StatelessWidget {
  final String profileImage;
  final String name;
  final String membershipStatus;
  final VoidCallback onEditProfile;

  const ProfileHeaderCard({
    super.key,
    this.profileImage = '',
    required this.name,
    required this.membershipStatus,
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
                border: Border.all(color: colors.primaryContainer, width: 4),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22000000),
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: ClipOval(
                child: profileImage.trim().isNotEmpty
                    ? Image.network(
                        profileImage,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return ColoredBox(
                            color: colors.surfaceContainer,
                            child: Icon(
                              Icons.person_rounded,
                              color: colors.primary,
                              size: 52,
                            ),
                          );
                        },
                      )
                    : ColoredBox(
                        color: colors.surfaceContainer,
                        child: Icon(
                          Icons.person_rounded,
                          color: colors.primary,
                          size: 52,
                        ),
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
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.verified_rounded, color: colors.primary, size: 17),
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
      ],
    );
  }
}
