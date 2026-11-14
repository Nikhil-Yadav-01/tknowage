import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../features/splash/presentation/splash_screen.dart';

class T9AApp extends StatelessWidget {
  const T9AApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'T9A',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      home: const SplashScreen(),
    );
  }
}
