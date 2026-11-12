
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'verification_status_screen.dart';

class SelfieVerificationScreen extends StatefulWidget {
  const SelfieVerificationScreen({super.key});

  @override
  State<SelfieVerificationScreen> createState() =>
      _SelfieVerificationScreenState();
}

class _SelfieVerificationScreenState
    extends State<SelfieVerificationScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  static const primary = Color(0xFF00658E);
  static const primaryLight = Color(0xFF35B6F6);
  static const background = Color(0xFFF6FAFF);
  static const textColor = Color(0xFF171C20);
  static const secondaryText = Color(0xFF3E4850);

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
            (camera) =>
        camera.lensDirection == CameraLensDirection.front,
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

      final oldCamera = _camera;

      setState(() {
        _camera = controller;
        _loading = false;
      });

      await oldCamera?.dispose();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _cameraError = 'Camera unavailable. Check camera permission.';
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      final camera = _camera;
      _camera = null;
      camera?.dispose();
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

  void _nextStep() {
    if (_camera == null || !_camera!.value.isInitialized) {
      _showMessage('Camera is not ready');
      return;
    }

    if (_step < 3) {
      setState(() {
        _step++;
      });
    } else {
      _captureSelfie();
    }
  }

  Future<void> _captureSelfie() async {
    final camera = _camera;

    if (camera == null ||
        !camera.value.isInitialized ||
        camera.value.isTakingPicture ||
        _capturing) {
      return;
    }

    setState(() {
      _capturing = true;
    });

    try {
      final selfie = await camera.takePicture();

      if (!mounted) return;

      setState(() {
        _selfie = selfie;
      });

      _showCapturedDialog();
    } catch (e) {
      if (mounted) {
        _showMessage('Unable to capture selfie');
      }
    } finally {
      if (mounted) {
        setState(() {
          _capturing = false;
        });
      }
    }
  }

  void _showCapturedDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.check_circle_outline,
                color: primary,
              ),
              SizedBox(width: 10),
              Expanded(child: Text('Selfie Captured')),
            ],
          ),
          content: const Text(
            'Your selfie has been captured. '
                'Identity and liveness verification are '
                'not yet connected to a verification service.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                setState(() {
                  _selfie = null;
                  _step = 0;
                });
              },
              child: const Text('Retake'),
            ),
            ElevatedButton(
              onPressed: () {
                final capturedPath = _selfie?.path;
                if (capturedPath == null || capturedPath.isEmpty) return;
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
                backgroundColor: primary,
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
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 1,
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
            padding: EdgeInsets.only(right: 18),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Color(0xFFE4E9EE),
              child: Icon(
                Icons.person_outline,
                color: primary,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 30, 20, 28),
              child: Column(
                children: [
                  const Text(
                    'Identity Check',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Position your face within the frame '
                        'and follow the prompts.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: secondaryText,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 38),

                  // CIRCULAR CAMERA PREVIEW
                  SizedBox(
                    width: 285,
                    height: 285,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        AnimatedBuilder(
                          animation: _ringController,
                          builder: (context, child) {
                            return Transform.rotate(
                              angle: _ringController.value * 6.28318,
                              child: SizedBox(
                                width: 283,
                                height: 283,
                                child: CircularProgressIndicator(
                                  value: 0.25,
                                  strokeWidth: 4,
                                  backgroundColor:
                                  const Color(0xFFDEE3E8),
                                  valueColor:
                                  const AlwaysStoppedAnimation(
                                    primaryLight,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),

                        Container(
                          width: 265,
                          height: 265,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 5,
                            ),
                          ),
                          child: ClipOval(
                            child: _buildCameraPreview(),
                          ),
                        ),

                        if (_capturing)
                          Container(
                            width: 265,
                            height: 265,
                            decoration: BoxDecoration(
                              color: primary.withAlpha(85),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: Colors.white,
                              ),
                            ),
                          ),

                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x16000000),
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.security,
                              color: primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 38),

                  // INSTRUCTION CARD
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(23),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(230),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: const Color(0xFFE0E8EB),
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
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: primaryLight.withAlpha(55),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _icons[_step],
                            size: 30,
                            color: primary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          _titles[_step],
                          style: const TextStyle(
                            color: textColor,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _descriptions[_step],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: secondaryText,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 23),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: (_step + 1) / 4,
                            minHeight: 7,
                            backgroundColor:
                            const Color(0xFFDEE3E8),
                            valueColor:
                            const AlwaysStoppedAnimation(
                              primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Prompts are manual; automatic '
                              'liveness detection is not enabled.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: secondaryText,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [primaryLight, primary],
                        ),
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(28),
                          onTap: _loading || _capturing
                              ? null
                              : _nextStep,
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
                    child: const Text(
                      'Need help with verification?',
                      style: TextStyle(
                        color: primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCameraPreview() {
    if (_loading) {
      return const ColoredBox(
        color: Color(0xFFE4E9EE),
        child: Center(
          child: CircularProgressIndicator(
            color: primary,
          ),
        ),
      );
    }

    final camera = _camera;

    if (camera == null || !camera.value.isInitialized) {
      return ColoredBox(
        color: const Color(0xFFE4E9EE),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.camera_alt_outlined,
                  color: primary,
                  size: 52,
                ),
                const SizedBox(height: 12),
                Text(
                  _cameraError ?? 'Camera unavailable',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: secondaryText,
                    fontSize: 12,
                  ),
                ),
                TextButton(
                  onPressed: _initializeCamera,
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }


    final previewSize = camera.value.previewSize;

    if (previewSize == null) {
      return const Center(
        child: CircularProgressIndicator(
          color: primary,
        ),
      );
    }

    return FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: previewSize.height,
        height: previewSize.width,
        child: CameraPreview(camera),
      ),
    );

  }
}
