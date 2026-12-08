import 'package:flutter/material.dart';

/// Pulsing animated microphone button rendered inside `VoiceSearchSheet`.
class VoiceMicOrb extends StatelessWidget {
  final Animation<double> pulseAnimation;
  final bool isListening;
  final bool isError;
  final Color accentColor;
  final VoidCallback onTap;

  const VoiceMicOrb({
    super.key,
    required this.pulseAnimation,
    required this.isListening,
    required this.isError,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedBuilder(
        animation: pulseAnimation,
        builder: (context, _) {
          final scale = isListening ? 1.0 + (pulseAnimation.value * 0.16) : 1.0;
          return Transform.scale(
            scale: scale,
            child: Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accentColor.withValues(alpha: 0.14),
              ),
              child: Center(
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accentColor,
                    boxShadow: [
                      BoxShadow(
                        color: accentColor.withValues(alpha: 0.28),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    isError ? Icons.mic_off_rounded : Icons.mic_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
