import 'dart:async';
import 'package:tknowage/shared/presentation/components/app_cached_network_image.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  // Keep headless widget tests fast and independent of path_provider/sqflite.
  AppImageCacheConfig.disableDiskCache = true;
  await testMain();
}
