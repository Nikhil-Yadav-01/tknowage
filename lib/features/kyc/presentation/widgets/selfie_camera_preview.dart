import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class SelfieCameraPreview extends StatelessWidget {
  final Animation<double> ringAnimation;
  final bool loading;
  final bool capturing;
  final CameraController? camera;
  final String? cameraError;
  final VoidCallback onRetry;

  const SelfieCameraPreview({
    super.key,
    required this.ringAnimation,
    required this.loading,
    required this.capturing,
    required this.camera,
    required this.cameraError,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SizedBox(
      width: 285,
      height: 285,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: ringAnimation,
            builder: (context, child) {
              return Transform.rotate(
                angle: ringAnimation.value * 6.28318,
                child: SizedBox(
                  width: 283,
                  height: 283,
                  child: CircularProgressIndicator(
                    value: 0.25,
                    strokeWidth: 4,
                    backgroundColor: colors.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation(colors.primaryContainer),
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
              border: Border.all(color: colors.surface, width: 5),
            ),
            child: ClipOval(child: _buildCameraPreview(context)),
          ),
          if (capturing)
            Container(
              width: 265,
              height: 265,
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.35),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [
                  BoxShadow(color: Color(0x16000000), blurRadius: 12),
                ],
              ),
              child: Icon(Icons.security, color: colors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraPreview(BuildContext context) {
    final colors = context.colors;

    if (loading) {
      return ColoredBox(
        color: colors.surfaceContainerHigh,
        child: Center(child: CircularProgressIndicator(color: colors.primary)),
      );
    }

    final activeCam = camera;

    if (activeCam == null || !activeCam.value.isInitialized) {
      return ColoredBox(
        color: colors.surfaceContainerHigh,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.camera_alt_outlined,
                  color: colors.primary,
                  size: 52,
                ),
                const SizedBox(height: 12),
                Text(
                  cameraError ?? 'Camera unavailable',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                TextButton(onPressed: onRetry, child: const Text('Retry')),
              ],
            ),
          ),
        ),
      );
    }

    final previewSize = activeCam.value.previewSize;

    if (previewSize == null) {
      return Center(child: CircularProgressIndicator(color: colors.primary));
    }

    return FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: previewSize.height,
        height: previewSize.width,
        child: CameraPreview(activeCam),
      ),
    );
  }
}
