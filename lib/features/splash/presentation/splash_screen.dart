import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/design/app_gradients.dart';
import '../../../core/design/app_durations.dart';
import '../../onboarding/presentation/onboarding_screen.dart';
import 'widgets/branding.dart';
import 'widgets/floating_book.dart';
import 'widgets/footer.dart';
import 'widgets/loading_bar.dart';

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
      duration: AppDurations.splashFade,
    )..forward();

    _floatController = AnimationController(
      vsync: this,
      duration: AppDurations.splashFloating,
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(
      begin: -10,
      end: 10,
    ).animate(
      CurvedAnimation(
        parent: _floatController,
        curve: AppDurations.defaultCurve,
      ),
    );

    _loadingController = AnimationController(
      vsync: this,
      duration: AppDurations.splashLoading,
    )..repeat();
  }

  void _startNavigationTimer() {
    _navigationTimer = Timer(
      AppDurations.splashTimer,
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
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _loadingController,
            builder: (context, _) => _buildAnimatedBackground(),
          ),
          Container(color: Colors.black.withValues(alpha: 0.20)),
          SafeArea(child: _buildSplashContent()),
        ],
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
          colors: AppGradients.splashColors,
        ),
      ),
    );
  }

  Widget _buildSplashContent() {
    return Column(
      children: [
        const Spacer(),
        FloatingBook(
          fadeAnimation: _fadeController,
          floatAnimation: _floatAnimation,
        ),
        const SizedBox(height: 40),
        Branding(fadeAnimation: _fadeController),
        const Spacer(),
        LoadingBar(loadingAnimation: _loadingController),
        const SizedBox(height: 35),
        Footer(fadeAnimation: _fadeController),
        const SizedBox(height: 60),
      ],
    );
  }
}
