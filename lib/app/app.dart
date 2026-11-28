import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/navigation/app_router.dart';
import '../core/storage/app_preferences_provider.dart';
import '../core/theme/app_theme.dart';

class T9AApp extends ConsumerWidget {
  const T9AApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(
      appPreferencesProvider.select((prefs) => prefs.darkModeEnabled),
    );

    return MaterialApp.router(
      title: 'T9A',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      routerConfig: AppRouter.router,
    );
  }
}
