import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/utils/context_extensions.dart';

/// Runtime image-cache controls shared by [AppCachedNetworkImage].
class AppImageCacheConfig {
  AppImageCacheConfig._();

  /// Optional custom cache manager (used for testing or custom eviction rules).
  static BaseCacheManager? cacheManagerOverride;

  /// When true (in headless widget tests), bypasses `flutter_cache_manager`
  /// platform-channel disk storage unless [cacheManagerOverride] is supplied.
  static bool disableDiskCache = false;

  /// Removes a cached image from both memory and disk caches.
  static Future<void> evict(String? rawUrl) async {
    final resolvedUrl = ApiEndpoints.resolveMediaUrl(rawUrl);
    if (resolvedUrl.isEmpty) return;
    if (disableDiskCache && cacheManagerOverride == null) {
      try {
        await NetworkImage(resolvedUrl).evict();
      } catch (_) {
        // Pure unit tests without an initialized PaintingBinding have no ImageCache.
      }
      return;
    }
    if (cacheManagerOverride != null) {
      await cacheManagerOverride!.removeFile(resolvedUrl);
      try {
        await CachedNetworkImageProvider(resolvedUrl).evict();
      } catch (_) {
        // Pure unit tests without an initialized PaintingBinding have no ImageCache.
      }
      return;
    }
    await CachedNetworkImage.evictFromCache(resolvedUrl);
  }
}

/// Shared network image widget with persistent disk/memory caching,
/// relative media URL resolution, loading spinner, and fallback icon/builder.
class AppCachedNetworkImage extends StatelessWidget {
  const AppCachedNetworkImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.fallbackIcon = Icons.menu_book_rounded,
    this.fallbackIconSize = 42,
    this.placeholderColor,
    this.indicatorColor,
    this.fallbackIconColor,
    this.fallbackBuilder,
    this.loadingBuilder,
    this.fadeInDuration = const Duration(milliseconds: 160),
  });

  final String imageUrl;
  final BoxFit fit;
  final double? width;
  final double? height;
  final IconData fallbackIcon;
  final double fallbackIconSize;
  final Color? placeholderColor;
  final Color? indicatorColor;
  final Color? fallbackIconColor;
  final Widget Function(BuildContext context)? fallbackBuilder;
  final WidgetBuilder? loadingBuilder;
  final Duration fadeInDuration;

  Widget _wrapDimensions(Widget child) {
    if (width == null && height == null) return child;
    return SizedBox(width: width, height: height, child: child);
  }

  Widget _buildLoading(BuildContext context) {
    if (loadingBuilder != null) {
      return _wrapDimensions(loadingBuilder!(context));
    }
    final colors = context.colors;
    return _wrapDimensions(
      ColoredBox(
        color: placeholderColor ?? colors.surfaceContainerHighest,
        child: Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: indicatorColor ?? colors.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildFallback(BuildContext context) {
    if (fallbackBuilder != null) {
      return _wrapDimensions(fallbackBuilder!(context));
    }
    final colors = context.colors;
    return _wrapDimensions(
      ColoredBox(
        color: placeholderColor ?? colors.surfaceContainerHighest,
        child: Center(
          child: Icon(
            fallbackIcon,
            color: fallbackIconColor ?? colors.primary,
            size: fallbackIconSize,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = ApiEndpoints.resolveMediaUrl(imageUrl);
    if (resolvedUrl.isEmpty) {
      return _buildFallback(context);
    }

    if (AppImageCacheConfig.disableDiskCache &&
        AppImageCacheConfig.cacheManagerOverride == null) {
      return Image.network(
        resolvedUrl,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (ctx, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return _buildLoading(ctx);
        },
        errorBuilder: (ctx, _, _) => _buildFallback(ctx),
      );
    }

    return CachedNetworkImage(
      imageUrl: resolvedUrl,
      cacheManager: AppImageCacheConfig.cacheManagerOverride,
      width: width,
      height: height,
      fit: fit,
      fadeInDuration: fadeInDuration,
      placeholder: (ctx, _) => _buildLoading(ctx),
      errorWidget: (ctx, _, _) => _buildFallback(ctx),
    );
  }
}
