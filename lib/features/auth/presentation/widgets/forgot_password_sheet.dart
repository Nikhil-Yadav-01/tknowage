import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/utils/app_validators.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../data/repositories/auth_repository_provider.dart';
import 'auth_gradient_button.dart';
import 'auth_text_field.dart';

/// Multi-step Forgot Password modal sheet connected to live backend:
/// Step 1: Enter 10-digit mobile or email -> `POST /send/otp`
/// Step 2: Verify 6-digit OTP -> `POST /verify/otp` (can go back to edit mobile/email)
/// Step 3: Set strong password -> `POST /api/Auth/forget-password`
class ForgotPasswordSheet extends ConsumerStatefulWidget {
  final String initialIdentifier;

  const ForgotPasswordSheet({
    super.key,
    this.initialIdentifier = '',
  });

  @override
  ConsumerState<ForgotPasswordSheet> createState() =>
      _ForgotPasswordSheetState();
}

class _ForgotPasswordSheetState extends ConsumerState<ForgotPasswordSheet> {
  final _step1Key = GlobalKey<FormState>();
  final _step2Key = GlobalKey<FormState>();
  final _step3Key = GlobalKey<FormState>();

  late final TextEditingController _identifierController;
  final _otpController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  int _step = 1;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _identifierController =
        TextEditingController(text: widget.initialIdentifier);
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final isResend = _step == 2;
    if (_step == 1) {
      if (!(_step1Key.currentState?.validate() ?? false)) return;
    } else {
      final err = AppValidators.emailOrMobile(_identifierController.text);
      if (err != null) {
        setState(() => _errorMessage = err);
        return;
      }
    }
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final repo = ref.read(authRepositoryProvider);
      await repo.sendOtp(phoneNumber: _identifierController.text);
      if (!mounted) return;
      if (isResend) {
        _otpController.clear();
        context.showSuccessSnackBar('A new OTP has been sent.');
      }
      setState(() {
        _isLoading = false;
        _step = 2;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e is AppFailure ? e.message : e.toString();
      });
    }
  }

  Future<void> _verifyOtp() async {
    if (!(_step2Key.currentState?.validate() ?? false)) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final repo = ref.read(authRepositoryProvider);
      await repo.verifyOtp(
        phoneNumber: _identifierController.text,
        otp: _otpController.text,
      );
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _step = 3;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e is AppFailure ? e.message : e.toString();
      });
    }
  }

  Future<void> _resetPassword() async {
    if (!(_step3Key.currentState?.validate() ?? false)) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final repo = ref.read(authRepositoryProvider);
      await repo.resetPassword(
        emailOrMobile: _identifierController.text,
        newPassword: _newPasswordController.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(
        AppValidators.normalizeEmailOrMobile(_identifierController.text),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e is AppFailure ? e.message : e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 8, 24, 24 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (_step > 1)
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: _isLoading
                        ? null
                        : () => setState(() {
                              _step--;
                              _errorMessage = null;
                            }),
                  ),
                Expanded(
                  child: Text(
                    _step == 1
                        ? 'Reset Password'
                        : _step == 2
                            ? 'Verify Identity'
                            : 'Create New Password',
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: _isLoading
                      ? null
                      : () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _step == 1
                  ? 'Enter your registered 10-digit mobile number or email to receive a verification code.'
                  : _step == 2
                      ? 'Enter the 6-digit OTP sent to ${AppValidators.normalizeEmailOrMobile(_identifierController.text)}.'
                      : 'Choose a strong password to secure your T9A account.',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 14,
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.errorContainer.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(
                    color: colors.error,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 18),
            if (_step == 1)
              Form(
                key: _step1Key,
                child: Column(
                  children: [
                    AuthTextField(
                      label: 'Email or 10-digit Mobile',
                      hintText: '9876543210 or email@example.com',
                      controller: _identifierController,
                      validator: AppValidators.emailOrMobile,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 20),
                    AuthGradientButton(
                      text: 'Send OTP',
                      loading: _isLoading,
                      onPressed: _sendOtp,
                    ),
                  ],
                ),
              )
            else if (_step == 2)
              Form(
                key: _step2Key,
                child: Column(
                  children: [
                    AuthTextField(
                      label: '6-Digit Verification Code',
                      hintText: 'Enter 6-digit OTP',
                      controller: _otpController,
                      validator: AppValidators.otpCode,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _isLoading ? null : _sendOtp,
                        child: const Text('Resend OTP'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    AuthGradientButton(
                      text: 'Verify OTP',
                      loading: _isLoading,
                      onPressed: _verifyOtp,
                    ),
                  ],
                ),
              )
            else
              Form(
                key: _step3Key,
                child: Column(
                  children: [
                    AuthTextField(
                      label: 'New Password',
                      hintText: 'Min 8 chars, upper, lower, digit & symbol',
                      controller: _newPasswordController,
                      obscureText: _obscurePassword,
                      validator: AppValidators.strongPassword,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    AuthTextField(
                      label: 'Confirm New Password',
                      hintText: 'Re-enter new password',
                      controller: _confirmPasswordController,
                      obscureText: _obscureConfirm,
                      validator: (v) => AppValidators.confirmPassword(
                        v,
                        _newPasswordController.text,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirm
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () =>
                            setState(() => _obscureConfirm = !_obscureConfirm),
                      ),
                    ),
                    const SizedBox(height: 20),
                    AuthGradientButton(
                      text: 'Reset Password',
                      loading: _isLoading,
                      onPressed: _resetPassword,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
