import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/auth_shell.dart';
import 'providers/otp_verification_controller.dart';
import 'widgets/otp_header.dart';
import 'widgets/otp_heading_section.dart';
import 'widgets/otp_security_illustration.dart';
import 'widgets/otp_success_overlay.dart';
import 'widgets/otp_verification_card.dart';

class OtpVerificationScreen extends ConsumerStatefulWidget {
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
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen>
    with SingleTickerProviderStateMixin {
  static const int _otpLength = 6;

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

  bool _showSuccessOverlay = false;

  @override
  void initState() {
    super.initState();
    _initializeSuccessAnimation();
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

  void _handleOtpChanged(String value, int index) {
    if (value.isNotEmpty && index < _otpLength - 1) {
      _focusNodes[index + 1].requestFocus();
    }

    final fullOtp = _controllers.map((c) => c.text).join();
    ref
        .read(otpVerificationControllerProvider(widget.maskedMobileNumber).notifier)
        .updateOtp(fullOtp);
  }

  void _handleBackspace(int index, KeyEvent event) {
    if (event.logicalKey != LogicalKeyboardKey.backspace) return;
    if (_controllers[index].text.isNotEmpty || index == 0) return;

    _focusNodes[index - 1].requestFocus();
  }

  Future<void> _verifyOtp() async {
    FocusScope.of(context).unfocus();

    final controller = ref.read(
      otpVerificationControllerProvider(widget.maskedMobileNumber).notifier,
    );

    try {
      final isSuccess = await controller.verifyOtp();
      if (!mounted || !isSuccess) return;

      setState(() {
        _showSuccessOverlay = true;
      });

      _successController.forward(from: 0);

      await Future<void>.delayed(const Duration(milliseconds: 1500));

      if (!mounted) return;
      if (widget.onVerificationSuccess != null) {
        widget.onVerificationSuccess!.call();
      } else {
        AppNavigator.toHome(context, clearStack: true);
      }
    } catch (e) {
      if (!mounted) return;
      final msg = e is AppFailure
          ? e.message
          : e.toString().replaceFirst('Exception: ', '');
      context.showErrorSnackBar(msg);
    }
  }

  Future<void> _resendOtp() async {
    final controller = ref.read(
      otpVerificationControllerProvider(widget.maskedMobileNumber).notifier,
    );

    try {
      await controller.resendOtp();
      for (final controller in _controllers) {
        controller.clear();
      }
      _focusNodes.first.requestFocus();
      if (!mounted) return;
      context.showSuccessSnackBar('A new verification code has been sent.');
    } catch (e) {
      if (!mounted) return;
      final msg = e is AppFailure
          ? e.message
          : e.toString().replaceFirst('Exception: ', '');
      context.showErrorSnackBar(msg);
    }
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
    final state = ref.watch(
      otpVerificationControllerProvider(widget.maskedMobileNumber),
    );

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
            secondsRemaining: state.secondsRemaining,
            timerText: state.timerText,
            onResend: _resendOtp,
            isVerifying: state.isVerifying,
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
