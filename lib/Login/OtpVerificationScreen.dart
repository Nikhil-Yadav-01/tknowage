// lib/screens/otp_verification_screen.dart

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
  State<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen>
    with SingleTickerProviderStateMixin {
  static const int _otpLength = 6;
  static const int _initialSeconds = 45;

  final List<TextEditingController> _controllers =
  List.generate(_otpLength, (_) => TextEditingController());

  final List<FocusNode> _focusNodes =
  List.generate(_otpLength, (_) => FocusNode());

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
    widget.onVerificationSuccess?.call();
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

    Navigator.of(context).maybePop();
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
    return Scaffold(
      backgroundColor: const Color(0xFFF6FAFF),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: _buildContent(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          if (_showSuccessOverlay) _buildSuccessOverlay(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: Color(0xB3F6FAFF),
        boxShadow: [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          _HeaderIconButton(
            icon: Icons.arrow_back_rounded,
            onPressed: _handleBack,
          ),
          const Expanded(
            child: Text(
              'T9A',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF00658E),
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      children: [
        const SizedBox(height: 32),
        _buildHeadingSection(),
        const SizedBox(height: 48),
        _buildOtpCard(),
        const SizedBox(height: 24),
        _buildSecurityIllustration(),
        const SizedBox(height: 48),
      ],
    );
  }

  Widget _buildHeadingSection() {
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: const BoxDecoration(
            color: Color(0x3335B6F6),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.verified_user_outlined,
            color: Color(0xFF00658E),
            size: 32,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Verify Identity',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF171C20),
            fontSize: 28,
            height: 1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text.rich(
          TextSpan(
            style: const TextStyle(
              color: Color(0xFF3E4850),
              fontSize: 16,
              height: 1.5,
            ),
            children: [
              const TextSpan(text: 'Enter the 6-digit code sent to '),
              TextSpan(
                text: widget.maskedMobileNumber,
                style: const TextStyle(
                  color: Color(0xFF171C20),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildOtpCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0x80E0E8ED),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 20,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildOtpFields(),
          const SizedBox(height: 28),
          _buildResendSection(),
          const SizedBox(height: 16),
          _buildVerifyButton(),
          const SizedBox(height: 16),
          TextButton(
            onPressed: widget.onChangeMobileNumber,
            child: const Text(
              'Change mobile number',
              style: TextStyle(
                color: Color(0xFF00658E),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpFields() {
    return LayoutBuilder(
      builder: (context, constraints) {
        const double spacing = 6;
        final double fieldWidth =
            (constraints.maxWidth - ((_otpLength - 1) * spacing)) / _otpLength;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            _otpLength,
                (index) => SizedBox(
              width: fieldWidth.clamp(40, 52),
              child: _OtpField(
                controller: _controllers[index],
                focusNode: _focusNodes[index],
                onChanged: (value) => _handleOtpChanged(value, index),
                onKeyEvent: (event) => _handleBackspace(index, event),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildResendSection() {
    final bool canResend = _secondsRemaining == 0;

    return GestureDetector(
      onTap: canResend ? _resendOtp : null,
      child: Text.rich(
        TextSpan(
          style: const TextStyle(
            color: Color(0xFF3E4850),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          children: [
            TextSpan(text: canResend ? '' : 'Resend in '),
            TextSpan(
              text: canResend ? 'Resend Now' : _timerText,
              style: TextStyle(
                color: const Color(0xFF00658E),
                fontWeight: FontWeight.w700,
                decoration:
                canResend ? TextDecoration.underline : TextDecoration.none,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerifyButton() {
    final bool enabled = _isOtpComplete && !_isVerifying;

    return AnimatedOpacity(
      opacity: enabled ? 1 : 0.5,
      duration: const Duration(milliseconds: 250),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF35B6F6),
                Color(0xFF00658E),
              ],
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x3335B6F6),
                blurRadius: 18,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(30),
            child: InkWell(
              onTap: enabled ? _verifyOtp : null,
              borderRadius: BorderRadius.circular(30),
              child: Center(
                child: _isVerifying
                    ? const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Verifying...',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 12),
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    ),
                  ],
                )
                    : const Text(
                  'Verify',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSecurityIllustration() {
    return Container(
      width: double.infinity,
      height: 128,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            Color(0x4D84CFFF),
            Color(0x0084CFFF),
          ],
        ),
      ),
      child: const Icon(
        Icons.safety_check_outlined,
        color: Color(0x3300658E),
        size: 112,
      ),
    );
  }

  Widget _buildSuccessOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.white.withValues(alpha: 0.92),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Center(
          child: ScaleTransition(
            scale: _successScale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildSuccessIcon(),
                const SizedBox(height: 32),
                const Text(
                  'Verified Successfully',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF171C20),
                    fontSize: 32,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                const SizedBox(
                  width: 280,
                  child: Text(
                    'Welcome back to the T9A collection. '
                        'Redirecting to your library...',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF3E4850),
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessIcon() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 128,
          height: 128,
          decoration: const BoxDecoration(
            color: Color(0x3335B6F6),
            shape: BoxShape.circle,
          ),
        ),
        Container(
          width: 96,
          height: 96,
          decoration: const BoxDecoration(
            color: Color(0xFF35B6F6),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Color(0x5535B6F6),
                blurRadius: 28,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: const Icon(
            Icons.check_circle_rounded,
            color: Colors.white,
            size: 50,
          ),
        ),
      ],
    );
  }
}

class _OtpField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final ValueChanged<KeyEvent> onKeyEvent;

  const _OtpField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onKeyEvent,
  });

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: FocusNode(),
      onKeyEvent: onKeyEvent,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.next,
        maxLength: 1,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
        ],
        style: const TextStyle(
          color: Color(0xFF171C20),
          fontSize: 24,
          fontWeight: FontWeight.w700,
        ),
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.zero,
          constraints: const BoxConstraints(
            minHeight: 56,
            maxHeight: 56,
          ),
          enabledBorder: _border(const Color(0xFFBDC8D1)),
          focusedBorder: _border(const Color(0xFF35B6F6), width: 2),
        ),
        onChanged: onChanged,
      ),
    );
  }

  OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(
        color: color,
        width: width,
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _HeaderIconButton({
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(
          icon,
          color: const Color(0xFF00658E),
        ),
        style: IconButton.styleFrom(
          shape: const CircleBorder(),
        ),
      ),
    );
  }
}