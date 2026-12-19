import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/shared/presentation/components/app_cached_network_image.dart';

class _SpyCacheManager extends Fake implements BaseCacheManager {
  final List<String> requestedUrls = [];
  final List<String> removedKeys = [];

  @override
  Stream<FileResponse> getFileStream(
    String url, {
    String? key,
    Map<String, String>? headers,
    bool withProgress = false,
  }) {
    requestedUrls.add(url);
    return Stream<FileResponse>.error(Exception('offline test stub'));
  }

  @override
  Future<void> removeFile(String key) async {
    removedKeys.add(key);
  }
}

void main() {
  group('AppCachedNetworkImage', () {
    testWidgets('renders default fallback icon when imageUrl is empty', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppCachedNetworkImage(
              imageUrl: '   ',
              fallbackIcon: Icons.storefront,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.storefront), findsOneWidget);
      expect(find.byType(CachedNetworkImage), findsNothing);
    });

    testWidgets('renders custom fallbackBuilder when imageUrl is empty', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppCachedNetworkImage(
              imageUrl: '',
              fallbackBuilder: (_) => const Text('CUSTOM_FALLBACK'),
            ),
          ),
        ),
      );

      expect(find.text('CUSTOM_FALLBACK'), findsOneWidget);
    });

    testWidgets(
      'uses CachedNetworkImage with normalized URL and custom cacheManager',
      (tester) async {
        final spyCache = _SpyCacheManager();
        final prevOverride = AppImageCacheConfig.cacheManagerOverride;
        final prevDisable = AppImageCacheConfig.disableDiskCache;
        AppImageCacheConfig.cacheManagerOverride = spyCache;
        AppImageCacheConfig.disableDiskCache = false;
        addTearDown(() {
          AppImageCacheConfig.cacheManagerOverride = prevOverride;
          AppImageCacheConfig.disableDiskCache = prevDisable;
        });

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 120,
                height: 160,
                child: AppCachedNetworkImage(
                  imageUrl: '/images/books/atomic.jpg',
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.byType(CachedNetworkImage), findsOneWidget);
        expect(
          spyCache.requestedUrls,
          contains('https://api.tknowage.in/images/books/atomic.jpg'),
        );
        // After stream error from spy cache, fallback icon appears.
        expect(find.byIcon(Icons.menu_book_rounded), findsOneWidget);
      },
    );
  });

  test('AppImageCacheConfig.evict normalizes relative URL and removes key', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final spyCache = _SpyCacheManager();
    final prevOverride = AppImageCacheConfig.cacheManagerOverride;
    final prevDisable = AppImageCacheConfig.disableDiskCache;
    AppImageCacheConfig.cacheManagerOverride = spyCache;
    AppImageCacheConfig.disableDiskCache = false;
    try {
      await AppImageCacheConfig.evict('/uploads/profile/avatar.png');
      expect(
        spyCache.removedKeys,
        ['https://api.tknowage.in/uploads/profile/avatar.png'],
      );
    } finally {
      AppImageCacheConfig.cacheManagerOverride = prevOverride;
      AppImageCacheConfig.disableDiskCache = prevDisable;
    }
  });
}
