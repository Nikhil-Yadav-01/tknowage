import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/design/app_gradients.dart';
import '../../../core/design/app_durations.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/navigation/route_guards.dart';
import '../../../core/storage/auth_flow_stage.dart';
import '../../../core/storage/local_storage.dart';
import '../../../core/utils/app_validators.dart';
import '../../auth/domain/models/otp_verification_state.dart';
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

    _floatAnimation = Tween<double>(begin: -10, end: 10).animate(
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
    _navigationTimer = Timer(AppDurations.splashTimer, _openOnboardingScreen);
  }

  void _openOnboardingScreen() {
    if (!mounted) return;
    final session = RouteGuards.sessionListenable.value;
    if (session.isAuthenticated && session.user != null) {
      final user = session.user!;
      final stage = (!user.isPhoneVerified && LocalStorage.hasPendingSignupWelcome)
          ? AuthFlowStage.authenticatedPendingWelcome
          : RouteGuards.currentStage;
      switch (stage) {
        case AuthFlowStage.authenticatedPendingWelcome:
          AppNavigator.toSignup(context);
          return;
        case AuthFlowStage.authenticated:
          final mobile = AppValidators.normalizeMobile10Digits(user.phoneNumber);
          AppNavigator.toOtpVerification(
            context,
            query: OtpVerificationQuery(
              identifier: mobile,
              displayTarget: AppValidators.indianMobile(mobile) == null
                  ? AppValidators.maskMobileForDisplay(mobile)
                  : '',
              flow: OtpVerificationFlow.postSignupKyc,
              allowEditIdentifier: true,
              autoSendOtpOnInit: true,
            ),
          );
          return;
        case AuthFlowStage.phoneOtpVerified:
          AppNavigator.toKycAadhaar(context);
          return;
        case AuthFlowStage.aadhaarVerified:
          AppNavigator.toKycPan(context);
          return;
        case AuthFlowStage.panVerified:
          AppNavigator.toKycBankDetails(context);
          return;
        case AuthFlowStage.homeLimited:
        case AuthFlowStage.fullyAuthorized:
        case AuthFlowStage.onboarding:
        case AuthFlowStage.unauthenticated:
          AppNavigator.toHome(context, clearStack: true);
          return;
      }
    } else if (session.isGuestSession) {
      AppNavigator.toHome(context, clearStack: true);
    } else if (LocalStorage.hasCompletedOnboarding) {
      AppNavigator.toLogin(context, clearStack: true);
    } else {
      AppNavigator.toOnboarding(context, replace: true);
    }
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
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: _loadingController,
            builder: (context, _) => _buildAnimatedBackground(),
          ),
          Container(color: Colors.black.withValues(alpha: 0.20)),
          Positioned.fill(
            child: SafeArea(child: _buildSplashContent()),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedBackground() {
    final double animationValue = _loadingController.value * pi * 2;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(sin(animationValue) * 0.5, -1),
          end: Alignment(1, cos(animationValue)),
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
