// lib/screens/otp_verification_screen.dart

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../shared/presentation/shells/auth_shell.dart';
import 'widgets/otp_header.dart';
import 'widgets/otp_heading_section.dart';
import 'widgets/otp_security_illustration.dart';
import 'widgets/otp_success_overlay.dart';
import 'widgets/otp_verification_card.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String maskedMobileNumber;
  final VoidCallback? onBack;
  final VoidCallback? onChangeMobileNumber;
  final VoidCallback? onVerificationSuccess;

  const OtpVerificationScreen({
    this.maskedMobileNumber = '+91 98XXX XXX01',
    this.onBack,
    this.onChangeMobileNumber,
    this.onVerificationSuccess,
    super.key,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen>
    with SingleTickerProviderStateMixin {
  static const int _otpLength = 6;
  static const int _initialSeconds = 45;

  final List<TextEditingController> _controllers = List.generate(
    _otpLength,
    (_) => TextEditingController(),
  );

  final List<FocusNode> _focusNodes = List.generate(
    _otpLength,
    (_) => FocusNode(),
  );

  late final AnimationController _successController;
  late final Animation<double> _successScale;

  Timer? _timer;
  int _secondsRemaining = _initialSeconds;
  bool _isVerifying = false;
  bool _showSuccessOverlay = false;

  bool get _isOtpComplete {
    return _controllers.every((controller) => controller.text.isNotEmpty);
  }

  String get _timerText {
    final int minutes = _secondsRemaining ~/ 60;
    final int seconds = _secondsRemaining % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _initializeSuccessAnimation();
    _startTimer();
  }

  void _initializeSuccessAnimation() {
    _successController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    _successScale = CurvedAnimation(
      parent: _successController,
      curve: Curves.easeInOut,
    );
  }

  void _startTimer() {
    _timer?.cancel();

    setState(() {
      _secondsRemaining = _initialSeconds;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() => _secondsRemaining = 0);
        return;
      }

      setState(() => _secondsRemaining--);
    });
  }

  void _handleOtpChanged(String value, int index) {
    if (value.isNotEmpty && index < _otpLength - 1) {
      _focusNodes[index + 1].requestFocus();
    }

    setState(() {});
  }

  void _handleBackspace(int index, KeyEvent event) {
    if (event.logicalKey != LogicalKeyboardKey.backspace) return;
    if (_controllers[index].text.isNotEmpty || index == 0) return;

    _focusNodes[index - 1].requestFocus();
  }

  Future<void> _verifyOtp() async {
    if (!_isOtpComplete || _isVerifying) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _isVerifying = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 1500));

    if (!mounted) return;

    setState(() {
      _isVerifying = false;
      _showSuccessOverlay = true;
    });

    _successController.forward(from: 0);

    await Future<void>.delayed(const Duration(seconds: 2));

    if (!mounted) return;
    if (widget.onVerificationSuccess != null) {
      widget.onVerificationSuccess!.call();
    } else {
      AppNavigator.toHome(context, clearStack: true);
    }
  }

  void _resendOtp() {
    if (_secondsRemaining > 0) return;

    for (final TextEditingController controller in _controllers) {
      controller.clear();
    }

    _focusNodes.first.requestFocus();
    _startTimer();
  }

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!.call();
      return;
    }

    AppNavigator.maybePop(context);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _successController.dispose();

    for (final TextEditingController controller in _controllers) {
      controller.dispose();
    }

    for (final FocusNode focusNode in _focusNodes) {
      focusNode.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      header: OtpHeader(onBack: _handleBack),
      overlay: _showSuccessOverlay
          ? OtpSuccessOverlay(scale: _successScale)
          : null,
      showGlow: false,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      maxWidth: 440,
      child: Column(
        children: [
          const SizedBox(height: 32),
          OtpHeadingSection(maskedMobileNumber: widget.maskedMobileNumber),
          const SizedBox(height: 48),
          OtpVerificationCard(
            controllers: _controllers,
            focusNodes: _focusNodes,
            onOtpChanged: _handleOtpChanged,
            onBackspace: _handleBackspace,
            secondsRemaining: _secondsRemaining,
            timerText: _timerText,
            onResend: _resendOtp,
            isVerifying: _isVerifying,
            onVerify: _verifyOtp,
            onChangeMobileNumber: widget.onChangeMobileNumber,
          ),
          const SizedBox(height: 24),
          const OtpSecurityIllustration(),
          const SizedBox(height: 48),
        ],
      ),
    );
  }
}
