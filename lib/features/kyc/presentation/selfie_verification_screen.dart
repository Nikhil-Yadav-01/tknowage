import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/kyc_step_shell.dart';
import 'verification_status_screen.dart';
import 'widgets/selfie_camera_preview.dart';
import 'widgets/selfie_instructions_card.dart';

class SelfieVerificationScreen extends StatefulWidget {
  const SelfieVerificationScreen({super.key});

  @override
  State<SelfieVerificationScreen> createState() =>
      _SelfieVerificationScreenState();
}

class _SelfieVerificationScreenState extends State<SelfieVerificationScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  CameraController? _camera;
  CameraDescription? _frontCamera;

  bool _loading = true;
  bool _capturing = false;
  String? _cameraError;
  XFile? _selfie;

  int _step = 0;

  late final AnimationController _ringController;

  final List<String> _titles = const [
    'Blink slowly',
    'Move head slowly',
    'Stay still',
    'Capture Selfie',
  ];

  final List<String> _descriptions = const [
    'Look directly at the camera',
    'Turn your head slightly to the right',
    'Keep your face centered',
    'Take a clear selfie to continue',
  ];

  final List<IconData> _icons = const [
    Icons.remove_red_eye_outlined,
    Icons.face_retouching_natural,
    Icons.center_focus_strong,
    Icons.camera_alt_outlined,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _cameraError = null;
      });
    }

    try {
      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        throw Exception('No camera available');
      }

      _frontCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        _frontCamera!,
        ResolutionPreset.high,
        enableAudio: false,
      );

      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      final oldController = _camera;
      _camera = controller;
      await oldController?.dispose();

      setState(() {
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _cameraError = 'Unable to start camera for liveness verification.';
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final camera = _camera;

    if (camera == null || !camera.value.isInitialized) return;

    if (state == AppLifecycleState.inactive) {
      camera.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ringController.dispose();
    _camera?.dispose();
    super.dispose();
  }

  Future<void> _nextStep() async {
    if (_step < 3) {
      setState(() {
        _step++;
      });
      return;
    }

    await _captureSelfie();
  }

  Future<void> _captureSelfie() async {
    if (_capturing) return;

    setState(() {
      _capturing = true;
    });

    try {
      final camera = _camera;

      if (camera != null && camera.value.isInitialized) {
        _selfie = await camera.takePicture();
      }

      if (!mounted) return;

      _showCapturedDialog();
    } catch (_) {
      if (!mounted) return;
      _showMessage('Failed to capture selfie.');
    } finally {
      if (mounted) {
        setState(() {
          _capturing = false;
        });
      }
    }
  }

  void _showCapturedDialog() {
    final capturedPath = _selfie?.path;
    final colors = context.colors;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text('Selfie Captured'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your selfie was captured on this device. '
                'KYC backend submission and verification '
                'are not connected yet.',
              ),
              if (capturedPath != null) ...[
                const SizedBox(height: 12),
                Text(
                  'Saved temporarily at: $capturedPath',
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => VerificationStatusScreen(
                      status: KycReviewStatus.underReview,
                      capturedSelfiePath: capturedPath,
                      submissionConfirmed: false,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Continue'),
            ),
          ],
        );
      },
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return KycStepShell(
      title: 'T9A',
      maxWidth: 500,
      padding: const EdgeInsets.fromLTRB(20, 30, 20, 28),
      body: Column(
        children: [
          Text(
            'Identity Check',
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Position your face within the frame '
            'and follow the prompts.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 15,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 38),
          SelfieCameraPreview(
            ringAnimation: _ringController,
            loading: _loading,
            capturing: _capturing,
            camera: _camera,
            cameraError: _cameraError,
            onRetry: _initializeCamera,
          ),
          const SizedBox(height: 38),
          SelfieInstructionsCard(
            step: _step,
            icon: _icons[_step],
            title: _titles[_step],
            description: _descriptions[_step],
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [colors.primaryContainer, colors.primary],
                ),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(28),
                  onTap: _loading || _capturing ? null : _nextStep,
                  child: Center(
                    child: Text(
                      _capturing
                          ? 'Capturing...'
                          : _step == 3
                          ? 'Capture Selfie'
                          : 'Next Instruction',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          TextButton(
            onPressed: () {
              _showMessage(
                'Keep your face well-lit, '
                'remove obstructions and '
                'allow camera access.',
              );
            },
            child: Text(
              'Need help with verification?',
              style: TextStyle(
                color: colors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
