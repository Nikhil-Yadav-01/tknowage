import 'package:flutter/material.dart';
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
    );
  }
}
