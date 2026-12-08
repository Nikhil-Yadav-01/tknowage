import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/app_validators.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/app_dialog.dart';
import '../../../shared/presentation/shells/auth_shell.dart';
import '../data/repositories/auth_repository_provider.dart';
import '../domain/models/otp_verification_state.dart';
import 'providers/auth_session_provider.dart';
import 'providers/otp_verification_controller.dart';
import 'widgets/auth_gradient_button.dart';
import 'widgets/auth_text_field.dart';
import 'widgets/otp_header.dart';
import 'widgets/otp_heading_section.dart';
import 'widgets/otp_security_illustration.dart';
import 'widgets/otp_success_overlay.dart';
import 'widgets/otp_verification_card.dart';

class OtpVerificationScreen extends ConsumerStatefulWidget {
  /// Raw identifier (10-digit mobile or email) used for `/send/otp` & `/verify/otp`.
  final String identifier;

  /// Masked/formatted target shown in the heading.
  final String maskedMobileNumber;

  /// Context controlling post-verification destination.
  final OtpVerificationFlow flow;

  /// Whether the user can update their mobile number directly on this screen.
  final bool allowEditIdentifier;

  /// Automatically sends initial OTP on screen mount (used when redirected by guards).
  final bool autoSendOtpOnInit;

  final VoidCallback? onBack;
  final VoidCallback? onChangeMobileNumber;
  final VoidCallback? onVerificationSuccess;

  const OtpVerificationScreen({
    this.identifier = '',
    this.maskedMobileNumber = '',
    this.flow = OtpVerificationFlow.postSignupKyc,
    this.allowEditIdentifier = true,
    this.autoSendOtpOnInit = false,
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

  late String _activeIdentifier;
  late String _activeDisplayTarget;
  bool _showSuccessOverlay = false;
  bool _didAutoSend = false;

  @override
  void initState() {
    super.initState();
    _initializeTargets();
    _initializeSuccessAnimation();
    if (widget.autoSendOtpOnInit && _activeIdentifier.isNotEmpty) {
      Future.microtask(_sendInitialOtpIfNeeded);
    }
  }

  Future<void> _sendInitialOtpIfNeeded() async {
    if (_didAutoSend || !mounted || _activeIdentifier.isEmpty) return;
    _didAutoSend = true;
    try {
      await ref
          .read(authRepositoryProvider)
          .sendOtp(phoneNumber: _activeIdentifier);
      if (!mounted) return;
      context.showSuccessSnackBar(
        'Verification code sent to $_activeDisplayTarget.',
      );
    } catch (e) {
      if (!mounted) return;
      ref
          .read(otpVerificationControllerProvider(_activeIdentifier).notifier)
          .setSecondsRemaining(0);
      final msg = e is AppFailure
          ? e.message
          : e.toString().replaceFirst('Exception: ', '');
      context.showErrorSnackBar(msg);
    }
  }

  void _initializeTargets() {
    final candidate = widget.identifier.trim().isNotEmpty
        ? widget.identifier.trim()
        : widget.maskedMobileNumber.trim();
    _activeIdentifier = AppValidators.normalizeEmailOrMobile(candidate);
    if (widget.maskedMobileNumber.trim().isNotEmpty) {
      _activeDisplayTarget = widget.maskedMobileNumber.trim();
    } else if (_activeIdentifier.isNotEmpty) {
      _activeDisplayTarget =
          AppValidators.indianMobile(_activeIdentifier) == null
              ? AppValidators.maskMobileForDisplay(_activeIdentifier)
              : _activeIdentifier;
    } else {
      _activeDisplayTarget = '';
    }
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
        .read(otpVerificationControllerProvider(_activeIdentifier).notifier)
        .updateOtp(fullOtp);
  }

  void _handleBackspace(int index, KeyEvent event) {
    if (event.logicalKey != LogicalKeyboardKey.backspace) return;
    if (_controllers[index].text.isNotEmpty || index == 0) return;

    _focusNodes[index - 1].requestFocus();
  }

  Future<void> _verifyOtp() async {
    FocusScope.of(context).unfocus();

    if (_activeIdentifier.trim().isEmpty) {
      context.showErrorSnackBar(
        'Mobile number is missing. Please enter your 10-digit mobile number first.',
      );
      await _promptEditMobileNumber();
      return;
    }

    final controller = ref.read(
      otpVerificationControllerProvider(_activeIdentifier).notifier,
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
      } else if (widget.flow == OtpVerificationFlow.postSignupKyc) {
        AppNavigator.toKycAadhaar(context);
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
    if (_activeIdentifier.trim().isEmpty) {
      await _promptEditMobileNumber();
      return;
    }

    final controller = ref.read(
      otpVerificationControllerProvider(_activeIdentifier).notifier,
    );

    try {
      await controller.resendOtp();
      for (final controller in _controllers) {
        controller.clear();
      }
      _focusNodes.first.requestFocus();
      if (!mounted) return;
      context.showSuccessSnackBar(
        'A new verification code has been sent to $_activeDisplayTarget.',
      );
    } catch (e) {
      if (!mounted) return;
      ref
          .read(otpVerificationControllerProvider(_activeIdentifier).notifier)
          .setSecondsRemaining(0);
      final msg = e is AppFailure
          ? e.message
          : e.toString().replaceFirst('Exception: ', '');
      context.showErrorSnackBar(msg);
    }
  }

  Future<void> _handleChangeMobileNumber() async {
    if (widget.onChangeMobileNumber != null) {
      widget.onChangeMobileNumber!.call();
      return;
    }
    await _promptEditMobileNumber();
  }

  Future<void> _promptEditMobileNumber() async {
    final sessionUser = ref.read(authSessionProvider).user;
    final needsName = sessionUser != null && sessionUser.name.trim().isEmpty;
    final needsEmail = sessionUser != null && sessionUser.email.trim().isEmpty;

    final editController = TextEditingController(
      text: AppValidators.indianMobile(_activeIdentifier) == null
          ? _activeIdentifier
          : '',
    );
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final Map<String, String>? result = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) {
        return AppDialog(
          icon: Icons.phonelink_setup_rounded,
          tone: AppDialogTone.info,
          title: 'Update Mobile Number',
          message:
              'Enter the 10-digit mobile number where you would like to receive your OTP.',
          showCloseButton: true,
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (needsName) ...[
                  AuthTextField(
                    label: 'Full Name',
                    hintText: 'Enter your full name',
                    controller: nameController,
                    validator: AppValidators.fullName,
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 12),
                ],
                if (needsEmail) ...[
                  AuthTextField(
                    label: 'Email Address',
                    hintText: 'email@example.com',
                    controller: emailController,
                    validator: AppValidators.email,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),
                ],
                AuthTextField(
                  label: '10-Digit Mobile Number',
                  hintText: '9876543210',
                  controller: editController,
                  keyboardType: TextInputType.phone,
                  validator: AppValidators.indianMobile,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            AppDialogAction(
              label: 'Cancel',
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            AppDialogAction(
              label: 'Update & Send OTP',
              isPrimary: true,
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.of(dialogContext).pop({
                    'mobile':
                        AppValidators.normalizeMobile10Digits(editController.text),
                    if (needsName) 'name': nameController.text.trim(),
                    if (needsEmail) 'email': emailController.text.trim(),
                  });
                }
              },
            ),
          ],
        );
      },
    );
    editController.dispose();
    nameController.dispose();
    emailController.dispose();

    final newMobile = result?['mobile'] ?? '';
    if (!mounted || newMobile.isEmpty) return;

    final controller = ref.read(
      otpVerificationControllerProvider(_activeIdentifier).notifier,
    );

    try {
      await controller.updateMobileAndResend(
        newMobile,
        nameOverride: result?['name'],
        emailOverride: result?['email'],
      );
      for (final c in _controllers) {
        c.clear();
      }
      if (!mounted) return;
      setState(() {
        _activeIdentifier = newMobile;
        _activeDisplayTarget = AppValidators.maskMobileForDisplay(newMobile);
      });
      _focusNodes.first.requestFocus();
      context.showSuccessSnackBar('Verification code sent to $_activeDisplayTarget');
    } catch (e) {
      if (!mounted) return;
      final msg = e is AppFailure ? e.message : e.toString();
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
    final colors = context.colors;
    final state = ref.watch(
      otpVerificationControllerProvider(_activeIdentifier),
    );
    final bool hasMissingTarget = _activeIdentifier.trim().isEmpty;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: AuthShell(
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
          OtpHeadingSection(
            maskedMobileNumber: hasMissingTarget
                ? 'Mobile number missing'
                : _activeDisplayTarget,
          ),
          const SizedBox(height: 32),
          if (hasMissingTarget)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colors.errorContainer.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.error.withValues(alpha: 0.4)),
              ),
              child: Column(
                children: [
                  Icon(Icons.phone_missed_rounded, color: colors.error, size: 36),
                  const SizedBox(height: 12),
                  Text(
                    'Mobile number not found',
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Please provide your 10-digit mobile number to receive a verification code.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 16),
                  AuthGradientButton(
                    text: 'Enter Mobile Number',
                    onPressed: _promptEditMobileNumber,
                  ),
                ],
              ),
            )
          else
            OtpVerificationCard(
              controllers: _controllers,
              focusNodes: _focusNodes,
              onOtpChanged: _handleOtpChanged,
              onBackspace: _handleBackspace,
              secondsRemaining: state.secondsRemaining,
              timerText: state.timerText,
              onResend: _resendOtp,
              isVerifying: state.isVerifying || state.isUpdatingMobile,
              onVerify: _verifyOtp,
              onChangeMobileNumber: widget.onChangeMobileNumber ??
                  (widget.allowEditIdentifier ? _handleChangeMobileNumber : null),
            ),
          if (ref.watch(authSessionProvider).isAuthenticated &&
              !(ref.watch(authSessionProvider).user?.isPhoneVerified ?? true)) ...[
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () async {
                await ref.read(authSessionProvider.notifier).logout();
                if (context.mounted) {
                  AppNavigator.toLogin(context, clearStack: true);
                }
              },
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('Use a different account'),
            ),
          ],
          const SizedBox(height: 24),
          const OtpSecurityIllustration(),
          const SizedBox(height: 32),
        ],
      ),
      ),
    );
  }
}
