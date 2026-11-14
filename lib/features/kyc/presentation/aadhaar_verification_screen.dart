
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_colors.dart';

/// T9A Aadhaar verification UI.
/// No UIDAI, OTP, or camera service is connected.
class AadhaarVerificationScreen extends StatefulWidget {
  const AadhaarVerificationScreen({super.key});

  @override
  State<AadhaarVerificationScreen> createState() =>
      _AadhaarVerificationScreenState();
}

class _AadhaarVerificationScreenState
    extends State<AadhaarVerificationScreen> {
  static const primary = AppColors.primary;
  static const sky = AppColors.primaryLight;
  static const surface = AppColors.backgroundLight;
  static const ink = AppColors.darkText;
  static const muted = AppColors.bodyText;
  static const border = AppColors.outlineVariant;

  final _aadhaar = TextEditingController();
  final _otp = List.generate(
    6,
        (_) => TextEditingController(),
  );
  final _focus = List.generate(
    6,
        (_) => FocusNode(),
  );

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
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _getOtp() {
    final number = _aadhaar.text.replaceAll(
      RegExp(r'\D'),
      '',
    );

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
    final aadhaarNumber = _aadhaar.text.replaceAll(
      RegExp(r'\D'),
      '',
    );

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
                        Navigator.pop(dialogContext, false);
                      },
                      icon: const Icon(
                        Icons.close,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AspectRatio(
                  aspectRatio: 1.6,
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: sky,
                        width: 2,
                      ),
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
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 22),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(dialogContext, true);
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

  BoxDecoration get cardDecoration {
    return BoxDecoration(
      color: Colors.white.withAlpha(230),
      border: Border.all(
        color: border.withAlpha(100),
      ),
      borderRadius: BorderRadius.circular(15),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0D000000),
          blurRadius: 16,
          offset: Offset(0, 4),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        backgroundColor: Colors.white.withAlpha(245),
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: primary,
          ),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'T9A',
          style: TextStyle(
            color: primary,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 20),
            child: CircleAvatar(
              backgroundColor: Color(0xFFE4E9EE),
              child: Icon(
                Icons.person_outline,
                color: primary,
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              20,
              28,
              20,
              36,
            ),
            children: [
              _progress(),
              const SizedBox(height: 30),
              const Text(
                'Aadhaar Verification',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: primary,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Verify your identity using UIDAI secure gateway.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: muted,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 28),

              // AADHAAR NUMBER CARD
              Container(
                padding: const EdgeInsets.all(22),
                decoration: cardDecoration,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Aadhaar Number',
                      style: TextStyle(
                        color: muted,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _aadhaar,
                      keyboardType: TextInputType.number,
                      obscureText: _obscure,
                      obscuringCharacter: '•',
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(12),
                      ],
                      decoration: InputDecoration(
                        hintText: 'Enter 12-digit Aadhaar number',
                        prefixIcon: const Icon(
                          Icons.fingerprint,
                          color: primary,
                        ),
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _obscure = !_obscure;
                            });
                          },
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                        filled: true,
                        fillColor: surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.shield_outlined,
                          size: 15,
                          color: muted,
                        ),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Your identity data must be processed '
                                'through an authorized secure '
                                'verification service.',
                            style: TextStyle(
                              color: muted,
                              fontSize: 11,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _button(
                      'Get OTP',
                      Icons.send_outlined,
                      _getOtp,
                    ),
                  ],
                ),
              ),

              // OTP SECTION
              if (_otpVisible) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: cardDecoration,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Enter 6-digit OTP',
                              style: TextStyle(
                                color: muted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: _getOtp,
                            child: const Text('Resend OTP'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: List.generate(
                          6,
                              (index) {
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: index == 5 ? 0 : 6,
                                ),
                                child: TextField(
                                  controller: _otp[index],
                                  focusNode: _focus[index],
                                  textAlign: TextAlign.center,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(1),
                                  ],
                                  onChanged: (value) {
                                    if (value.isNotEmpty &&
                                        index < 5) {
                                      _focus[index + 1].requestFocus();
                                    }

                                    if (value.isEmpty && index > 0) {
                                      _focus[index - 1].requestFocus();
                                    }
                                  },
                                  decoration: InputDecoration(
                                    counterText: '',
                                    filled: true,
                                    fillColor: surface,
                                    contentPadding:
                                    const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius:
                                      BorderRadius.circular(9),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 26),

              // CARD SCANNING
              const Text(
                'Physical Card Scan',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: primary,
                ),
              ),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 410) {
                    return Column(
                      children: [
                        _scanTile('front', _frontCaptured),
                        const SizedBox(height: 12),
                        _scanTile('back', _backCaptured),
                      ],
                    );
                  }

                  return Row(
                    children: [
                      Expanded(
                        child: _scanTile(
                          'front',
                          _frontCaptured,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _scanTile(
                          'back',
                          _backCaptured,
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 24),

              // CONSENT
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F4F9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: border.withAlpha(70),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      value: _consent,
                      activeColor: primary,
                      onChanged: (value) {
                        setState(() {
                          _consent = value ?? false;
                        });
                      },
                    ),
                    const Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(top: 9),
                        child: Text(
                          'I hereby give my voluntary consent to '
                              'T9A to fetch my identity details from '
                              'UIDAI for the purpose of account '
                              'verification as per the Aadhaar Act.',
                          style: TextStyle(
                            color: muted,
                            height: 1.5,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),
              _button(
                'Verify & Continue',
                Icons.verified_user_outlined,
                _verify,
                color: const Color(0xFF006495),
              ),
              const SizedBox(height: 12),
              const Text(
                'Demo interface only — no Aadhaar '
                    'information is sent or verified.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  color: muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _progress() {
    return Row(
      children: [
        _step('1', 'Details', true),
        Expanded(
          child: Container(
            height: 1,
            color: border,
            margin: const EdgeInsets.symmetric(
              horizontal: 16,
            ),
          ),
        ),
        _step('2', 'Review', false),
      ],
    );
  }

  Widget _step(
      String number,
      String caption,
      bool active,
      ) {
    return Column(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor:
          active ? primary : const Color(0xFFDEE3E8),
          child: Text(
            number,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: active ? Colors.white : muted,
            ),
          ),
        ),
        const SizedBox(height: 7),
        Text(
          caption,
          style: TextStyle(
            color: active ? primary : muted,
            fontSize: 12,
            fontWeight:
            active ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _scanTile(String side, bool captured) {
    return InkWell(
      onTap: () => _scan(side),
      borderRadius: BorderRadius.circular(13),
      child: Container(
        width: double.infinity,
        height: 148,
        decoration: BoxDecoration(
          color: const Color(0xFFE4E9EE),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: captured ? primary : border,
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              captured
                  ? Icons.check_circle_outline
                  : Icons.photo_camera_outlined,
              size: 38,
              color: captured
                  ? primary
                  : const Color(0xFF6E7881),
            ),
            const SizedBox(height: 10),
            Text(
              captured
                  ? '${side == 'front' ? 'Front' : 'Back'} Preview (Demo)'
                  : 'Scan ${side == 'front' ? 'Front' : 'Back'} Side',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: captured
                    ? primary
                    : const Color(0xFF6E7881),
              ),
            ),
            if (captured)
              const Text(
                'Tap to retake',
                style: TextStyle(
                  fontSize: 11,
                  color: muted,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _button(
      String text,
      IconData icon,
      VoidCallback onPressed, {
        Color color = primary,
      }) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: Icon(
          icon,
          size: 19,
        ),
        label: Text(
          text,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
