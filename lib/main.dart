// lib/main.dart

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import 'OnbordingScreen/screens/onboarding_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const T9AApp());
}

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

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _floatController;
  late final AnimationController _fadeController;
  late final AnimationController _loadingController;
  late final Animation<double> _floatAnimation;

  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startNavigationTimer();
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(
      begin: -10,
      end: 10,
    ).animate(
      CurvedAnimation(
        parent: _floatController,
        curve: Curves.easeInOut,
      ),
    );

    _loadingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  void _startNavigationTimer() {
    _navigationTimer = Timer(
      const Duration(seconds: 4),
      _openOnboardingScreen,
    );
  }

  void _openOnboardingScreen() {
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 500),
        reverseTransitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (context, animation, secondaryAnimation) {
          return const OnboardingScreen();
        },
        transitionsBuilder: (
            context,
            animation,
            secondaryAnimation,
            child,
            ) {
          final curvedAnimation = CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOut,
          );

          return FadeTransition(
            opacity: curvedAnimation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.08, 0),
                end: Offset.zero,
              ).animate(curvedAnimation),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _fadeController.dispose();
    _floatController.dispose();
    _loadingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _loadingController,
        builder: (context, child) {
          return Stack(
            children: [
              _buildAnimatedBackground(),
              Container(color: Colors.black.withValues(alpha: 0.20)),
              SafeArea(child: _buildSplashContent()),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAnimatedBackground() {
    final double animationValue = _loadingController.value * pi * 2;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(
            sin(animationValue) * 0.5,
            -1,
          ),
          end: Alignment(
            1,
            cos(animationValue),
          ),
          colors: const [
            Color(0xFF081A33),
            Color(0xFF35B6F6),
            Color(0xFF66D5FF),
          ],
        ),
      ),
    );
  }

  Widget _buildSplashContent() {
    return Column(
      children: [
        const Spacer(),
        _buildFloatingBook(),
        const SizedBox(height: 40),
        _buildBranding(),
        const Spacer(),
        _buildLoadingBar(),
        const SizedBox(height: 35),
        _buildFooter(),
        const SizedBox(height: 60),
      ],
    );
  }

  Widget _buildFloatingBook() {
    return FadeTransition(
      opacity: _fadeController,
      child: AnimatedBuilder(
        animation: _floatAnimation,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, _floatAnimation.value),
            child: child,
          );
        },
        child: SizedBox(
          height: 220,
          width: 220,
          child: Image.asset(
            'assets/images/book.png',
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(
                Icons.auto_stories_rounded,
                color: Colors.white,
                size: 150,
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBranding() {
    return FadeTransition(
      opacity: _fadeController,
      child: const Column(
        children: [
          Text(
            'T9A',
            style: TextStyle(
              color: Colors.white,
              fontSize: 52,
              fontWeight: FontWeight.bold,
              letterSpacing: -1,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'TKNOWAGE',
            style: TextStyle(
              color: Colors.white70,
              letterSpacing: 8,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 90),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const double indicatorWidth = 90;
          final double travelDistance =
              constraints.maxWidth + indicatorWidth;

          return ClipRRect(
            borderRadius: BorderRadius.circular(50),
            child: Container(
              height: 3,
              color: Colors.white24,
              child: Stack(
                children: [
                  Positioned(
                    left: (_loadingController.value * travelDistance) -
                        indicatorWidth,
                    child: Container(
                      width: indicatorWidth,
                      height: 3,
                      decoration: BoxDecoration(
                        color: const Color(0xFF35B6F6),
                        borderRadius: BorderRadius.circular(50),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFooter() {
    return FadeTransition(
      opacity: _fadeController,
      child: const Column(
        children: [
          Text(
            'Your Reading Journey Starts Here',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontStyle: FontStyle.italic,
            ),
          ),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Powered by ',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 13,
                ),
              ),
              Text(
                'TknowAge Ecosystem',
                style: TextStyle(
                  color: Color(0xFF35B6F6),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}