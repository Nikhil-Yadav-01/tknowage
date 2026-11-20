import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/kyc_step_shell.dart';
import 'providers/selfie_verification_controller.dart';
import 'verification_status_screen.dart' show KycReviewStatus;
import 'widgets/selfie_camera_preview.dart';
import 'widgets/selfie_instructions_card.dart';

/// Screen guiding the user through liveness face prompts and selfie capture.
class SelfieVerificationScreen extends ConsumerStatefulWidget {
  const SelfieVerificationScreen({super.key});

  @override
  ConsumerState<SelfieVerificationScreen> createState() =>
      _SelfieVerificationScreenState();
}

class _SelfieVerificationScreenState
    extends ConsumerState<SelfieVerificationScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  CameraController? _camera;
  CameraDescription? _frontCamera;
  late final AnimationController _ringController;

  static const List<IconData> _icons = [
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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _initializeCamera();
      }
    });
  }

  Future<void> _initializeCamera() async {
    final controller =
        ref.read(selfieVerificationControllerProvider.notifier);
    controller.setCameraLoading(true);
    controller.setCameraError(null);

    try {
      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        throw Exception('No camera available');
      }

      _frontCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      final camController = CameraController(
        _frontCamera!,
        ResolutionPreset.high,
        enableAudio: false,
      );

      await camController.initialize();

      if (!mounted) {
        await camController.dispose();
        return;
      }

      final oldController = _camera;
      _camera = camController;
      await oldController?.dispose();

      controller.setCameraLoading(false);
    } catch (_) {
      if (!mounted) return;
      controller.setCameraLoading(false);
      controller.setCameraError(
        'Unable to start camera for liveness verification.',
      );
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
    final state = ref.read(selfieVerificationControllerProvider);
    final controller =
        ref.read(selfieVerificationControllerProvider.notifier);

    if (state.currentStep < 3) {
      controller.nextStep();
      return;
    }

    await _captureSelfie();
  }

  Future<void> _captureSelfie() async {
    final state = ref.read(selfieVerificationControllerProvider);
    if (state.isCapturing) return;

    final controller =
        ref.read(selfieVerificationControllerProvider.notifier);
    controller.setCapturing(true);

    try {
      final camera = _camera;
      String selfiePath;

      if (camera != null && camera.value.isInitialized) {
        final xfile = await camera.takePicture();
        selfiePath = xfile.path;
      } else {
        selfiePath = 'simulated_selfie_${DateTime.now().millisecondsSinceEpoch}.jpg';
      }

      controller.setCapturedSelfie(selfiePath);
      controller.setCapturing(false);

      if (!mounted) return;
      _showCapturedDialog(selfiePath);
    } catch (_) {
      if (!mounted) return;
      controller.setCapturing(false);
      context.showErrorSnackBar('Failed to capture selfie.');
    }
  }

  void _showCapturedDialog(String capturedPath) {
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
              const SizedBox(height: 12),
              Text(
                'Saved temporarily at: $capturedPath',
                style: TextStyle(
                  fontSize: 12,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () async {
                AppNavigator.pop(dialogContext);
                try {
                  await ref
                      .read(selfieVerificationControllerProvider.notifier)
                      .submitVerification();
                } catch (_) {}
                if (!mounted) return;
                AppNavigator.toKycVerificationStatus(
                  context,
                  replace: true,
                  status: KycReviewStatus.underReview,
                  capturedSelfiePath: capturedPath,
                  submissionConfirmed: true,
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

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final state = ref.watch(selfieVerificationControllerProvider);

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
            loading: state.isCameraLoading,
            capturing: state.isCapturing,
            camera: _camera,
            cameraError: state.cameraError,
            onRetry: _initializeCamera,
          ),
          const SizedBox(height: 38),
          SelfieInstructionsCard(
            step: state.currentStep,
            icon: _icons[state.currentStep],
            title: state.title,
            description: state.description,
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
                  onTap: state.isCameraLoading || state.isCapturing
                      ? null
                      : _nextStep,
                  child: Center(
                    child: Text(
                      state.isCapturing
                          ? 'Capturing...'
                          : state.isFinalStep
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
              context.showInfoSnackBar(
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
