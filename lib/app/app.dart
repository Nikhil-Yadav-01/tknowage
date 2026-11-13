import 'package:flutter/material.dart';
import '../features/splash/presentation/splash_screen.dart';

class T9AApp extends StatelessWidget {
  const T9AApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'T9A',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6FAFF),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF35B6F6),
          primary: const Color(0xFF35B6F6),
          secondary: const Color(0xFF00658E),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
