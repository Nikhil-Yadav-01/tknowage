import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/kyc_step_shell.dart';
import 'providers/aadhaar_verification_controller.dart';
import 'widgets/aadhaar_consent_card.dart';
import 'widgets/aadhaar_number_card.dart';
import 'widgets/aadhaar_otp_card.dart';
import 'widgets/aadhaar_scan_section.dart';
import 'widgets/kyc_step_progress.dart';

/// T9A Aadhaar verification UI with Riverpod 3-layer integration.
class AadhaarVerificationScreen extends ConsumerStatefulWidget {
  const AadhaarVerificationScreen({super.key});

  @override
  ConsumerState<AadhaarVerificationScreen> createState() =>
      _AadhaarVerificationScreenState();
}

class _AadhaarVerificationScreenState
    extends ConsumerState<AadhaarVerificationScreen> {
  final _aadhaar = TextEditingController();
  final _otp = List.generate(6, (_) => TextEditingController());
  final _focus = List.generate(6, (_) => FocusNode());

  @override
  void dispose() {
    _aadhaar.dispose();

    for (final controller in _otp) {
      controller.dispose();
    }

    for (final node in _focus) {
      node.dispose();
    }

    super.dispose();
  }

  Future<void> _getOtp() async {
    final controller = ref.read(aadhaarVerificationControllerProvider.notifier);
    controller.updateAadhaar(_aadhaar.text);

    try {
      await controller.requestOtp();
      if (!mounted) return;
      context.showSuccessSnackBar(
        'OTP sent to your UIDAI registered mobile number',
      );
    } catch (e) {
      if (!mounted) return;
      final msg = e is AppFailure
          ? e.message
          : e.toString().replaceFirst('Exception: ', '');
      context.showErrorSnackBar(msg);
    }
  }

  Future<void> _verify() async {
    final controller = ref.read(aadhaarVerificationControllerProvider.notifier);
    controller.updateAadhaar(_aadhaar.text);
    controller.updateOtp(_otp.map((e) => e.text).join());

    try {
      final success = await controller.submitVerification();
      if (!mounted) return;
      if (success) {
        context.showSuccessSnackBar('Aadhaar verified successfully');
        AppNavigator.toKycSelfie(context);
      }
    } catch (e) {
      if (!mounted) return;
      final msg = e is AppFailure
          ? e.message
          : e.toString().replaceFirst('Exception: ', '');
      context.showErrorSnackBar(msg);
    }
  }

  Future<void> _scan(String side) async {
    final skyColor = Theme.of(context).colorScheme.primaryContainer;

    final captured = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: const Color(0xFF102C3C),
          insetPadding: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Scanning ${side == 'front' ? 'Front' : 'Back'}...',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 19,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        AppNavigator.pop(dialogContext, false);
                      },
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AspectRatio(
                  aspectRatio: 1.6,
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: skyColor, width: 2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.badge_outlined,
                        size: 78,
                        color: Color(0x66FFFFFF),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Align the card within the frame '
                  'and ensure there is no glare.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Camera preview is not connected '
                  '(demo only).',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
                const SizedBox(height: 22),
                ElevatedButton.icon(
                  onPressed: () {
                    AppNavigator.pop(dialogContext, true);
                  },
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Simulate Capture'),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || captured != true) return;

    final controller = ref.read(aadhaarVerificationControllerProvider.notifier);
    if (side == 'front') {
      controller.setFrontCaptured(true, path: 'simulated_aadhaar_front.jpg');
    } else {
      controller.setBackCaptured(true, path: 'simulated_aadhaar_back.jpg');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final state = ref.watch(aadhaarVerificationControllerProvider);

    return KycStepShell(
      title: 'T9A',
      maxWidth: 600,
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 36),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const KycStepProgress(currentStep: 1),
          const SizedBox(height: 30),
          Text(
            'Aadhaar Verification',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.primary,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Verify your identity using UIDAI secure gateway.',
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 14),
          ),
          const SizedBox(height: 28),
          AadhaarNumberCard(
            controller: _aadhaar,
            obscure: state.isObscure,
            onToggleObscure: () {
              ref
                  .read(aadhaarVerificationControllerProvider.notifier)
                  .toggleObscure();
            },
            onGetOtp: state.isRequestingOtp ? () {} : _getOtp,
          ),
          if (state.isOtpSent) ...[
            const SizedBox(height: 16),
            AadhaarOtpCard(
              controllers: _otp,
              focusNodes: _focus,
              onResendOtp: state.isRequestingOtp ? () {} : _getOtp,
            ),
          ],
          const SizedBox(height: 26),
          AadhaarScanSection(
            frontCaptured: state.isFrontCaptured,
            backCaptured: state.isBackCaptured,
            onScan: _scan,
          ),
          const SizedBox(height: 24),
          AadhaarConsentCard(
            consent: state.hasConsent,
            onConsentChanged: (value) {
              ref
                  .read(aadhaarVerificationControllerProvider.notifier)
                  .setConsent(value ?? false);
            },
          ),
          const SizedBox(height: 18),
          _button(
            'Verify & Continue',
            Icons.verified_user_outlined,
            state.isSubmitting ? () {} : _verify,
            color: colors.secondary,
            isLoading: state.isSubmitting,
          ),
          const SizedBox(height: 12),
          Text(
            'Demo interface only — no Aadhaar '
            'information is sent or verified.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _button(
    String text,
    IconData icon,
    VoidCallback onPressed, {
    Color? color,
    bool isLoading = false,
  }) {
    final effectiveColor = color ?? Theme.of(context).colorScheme.primary;

    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton.icon(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: effectiveColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: isLoading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Icon(icon, size: 19),
        label: Text(
          isLoading ? 'Verifying...' : text,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
