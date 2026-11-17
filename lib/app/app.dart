import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/navigation/app_router.dart';
import '../core/theme/app_theme.dart';

class T9AApp extends StatelessWidget {
  const T9AApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'T9A',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      routerConfig: AppRouter.router,
      shortcuts: <ShortcutActivator, Intent>{
        ...WidgetsApp.defaultShortcuts,
        const SingleActivator(LogicalKeyboardKey.pageDown): const ScrollIntent(
          direction: AxisDirection.down,
          type: ScrollIncrementType.page,
        ),
        const SingleActivator(LogicalKeyboardKey.pageUp): const ScrollIntent(
          direction: AxisDirection.up,
          type: ScrollIncrementType.page,
        ),
        const SingleActivator(LogicalKeyboardKey.numpad3): const ScrollIntent(
          direction: AxisDirection.down,
          type: ScrollIncrementType.page,
        ),
        const SingleActivator(LogicalKeyboardKey.numpad9): const ScrollIntent(
          direction: AxisDirection.up,
          type: ScrollIncrementType.page,
        ),
      },
    );
  }
}
