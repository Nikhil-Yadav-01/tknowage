import 'package:flutter/material.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/kyc_step_shell.dart';
import 'widgets/aadhaar_consent_card.dart';
import 'widgets/aadhaar_number_card.dart';
import 'widgets/aadhaar_otp_card.dart';
import 'widgets/aadhaar_scan_section.dart';
import 'widgets/kyc_step_progress.dart';

/// T9A Aadhaar verification UI.
/// No UIDAI, OTP, or camera service is connected.
class AadhaarVerificationScreen extends StatefulWidget {
  const AadhaarVerificationScreen({super.key});

  @override
  State<AadhaarVerificationScreen> createState() =>
      _AadhaarVerificationScreenState();
}

class _AadhaarVerificationScreenState extends State<AadhaarVerificationScreen> {
  final _aadhaar = TextEditingController();
  final _otp = List.generate(6, (_) => TextEditingController());
  final _focus = List.generate(6, (_) => FocusNode());

  bool _otpVisible = false;
  bool _consent = false;
  bool _frontCaptured = false;
  bool _backCaptured = false;
  bool _obscure = true;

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

  void _message(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  void _getOtp() {
    final number = _aadhaar.text.replaceAll(RegExp(r'\D'), '');

    if (number.length != 12) {
      _message('Enter a valid 12-digit Aadhaar number');
      return;
    }

    setState(() {
      _otpVisible = true;
    });

    _message(
      'Demo only: No OTP has been sent. '
      'Connect an authorized KYC provider.',
    );
  }

  void _verify() {
    final aadhaarNumber = _aadhaar.text.replaceAll(RegExp(r'\D'), '');

    final otpValue = _otp.map((e) => e.text).join();

    if (aadhaarNumber.length != 12) {
      _message('Enter your 12-digit Aadhaar number');
      return;
    }

    if (!_otpVisible || otpValue.length != 6) {
      _message('Enter the 6-digit OTP');
      return;
    }

    if (!_frontCaptured || !_backCaptured) {
      _message('Capture both sides of your document');
      return;
    }

    if (!_consent) {
      _message('Consent is required to continue');
      return;
    }

    _message(
      'Demo complete. Identity is not verified. '
      'Backend integration is required.',
    );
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

    setState(() {
      if (side == 'front') {
        _frontCaptured = true;
      } else {
        _backCaptured = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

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
            obscure: _obscure,
            onToggleObscure: () {
              setState(() {
                _obscure = !_obscure;
              });
            },
            onGetOtp: _getOtp,
          ),
          if (_otpVisible) ...[
            const SizedBox(height: 16),
            AadhaarOtpCard(
              controllers: _otp,
              focusNodes: _focus,
              onResendOtp: _getOtp,
            ),
          ],
          const SizedBox(height: 26),
          AadhaarScanSection(
            frontCaptured: _frontCaptured,
            backCaptured: _backCaptured,
            onScan: _scan,
          ),
          const SizedBox(height: 24),
          AadhaarConsentCard(
            consent: _consent,
            onConsentChanged: (value) {
              setState(() {
                _consent = value ?? false;
              });
            },
          ),
          const SizedBox(height: 18),
          _button(
            'Verify & Continue',
            Icons.verified_user_outlined,
            _verify,
            color: colors.secondary,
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
  }) {
    final effectiveColor = color ?? Theme.of(context).colorScheme.primary;

    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: effectiveColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: Icon(icon, size: 19),
        label: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}
