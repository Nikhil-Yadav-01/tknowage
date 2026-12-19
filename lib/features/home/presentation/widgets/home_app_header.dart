import 'package:flutter/material.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/presentation/components/app_cached_network_image.dart';

/// Leading circular avatar and optional membership tier badge for [HomeScreen].
class HomeHeaderLeading extends StatelessWidget {
  final String? imageUrl;
  final String? userName;
  final String? badgeLabel;
  final VoidCallback? onTap;

  const HomeHeaderLeading({
    super.key,
    this.imageUrl,
    this.userName,
    this.badgeLabel,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final cleanUrl = ApiEndpoints.resolveMediaUrl(imageUrl);
    final hasNetworkImage =
        cleanUrl.startsWith('http://') || cleanUrl.startsWith('https://');
    final cleanBadge = badgeLabel?.trim() ?? '';

    return Semantics(
      button: onTap != null,
      label: 'Open profile',
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: colors.primaryContainer, width: 2),
            ),
            child: ClipOval(
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: onTap,
                  child: hasNetworkImage
                      ? AppCachedNetworkImage(
                          imageUrl: cleanUrl,
                          placeholderColor: colors.surfaceContainer,
                          fallbackBuilder: (_) =>
                              _AvatarFallback(userName: userName),
                        )
                      : _AvatarFallback(userName: userName),
                ),
              ),
            ),
          ),
          if (cleanBadge.isNotEmpty)
            Positioned(
              right: -6,
              bottom: -5,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    cleanBadge,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AvatarFallback extends StatelessWidget {
  final String? userName;

  const _AvatarFallback({this.userName});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final trimmed = userName?.trim() ?? '';
    if (trimmed.isEmpty) {
      return ColoredBox(
        color: colors.surfaceContainer,
        child: Icon(Icons.person_rounded, color: colors.primary),
      );
    }

    return ColoredBox(
      color: colors.surfaceContainer,
      child: Center(
        child: Text(
          trimmed.substring(0, 1).toUpperCase(),
          style: TextStyle(
            color: colors.primary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// Greeting and active default location subtitle for [HomeScreen].
class HomeHeaderTitle extends StatelessWidget {
  final String greeting;
  final String locationLabel;
  final VoidCallback? onNameTap;
  final VoidCallback? onAddressTap;

  const HomeHeaderTitle({
    super.key,
    required this.greeting,
    required this.locationLabel,
    this.onNameTap,
    this.onAddressTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onNameTap,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                greeting,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 21,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 2),
        Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onAddressTap,
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    color: colors.onSurfaceVariant,
                    size: 15,
                  ),
                  const SizedBox(width: 3),
                  Flexible(
                    child: Text(
                      locationLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (onAddressTap != null) ...[
                    const SizedBox(width: 2),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: colors.onSurfaceVariant,
                      size: 15,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
