import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class StatusIllustration extends StatefulWidget {
  const StatusIllustration({super.key});

  @override
  State<StatusIllustration> createState() => _StatusIllustrationState();
}

class _StatusIllustrationState extends State<StatusIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _float;

  @override
  void initState() {
    super.initState();
    _float = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  Widget _line(ColorScheme colors, double width) => Container(
    width: width,
    height: 9,
    decoration: BoxDecoration(
      color: colors.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(12),
    ),
  );

  Widget _bubble(IconData icon, Color color) => Container(
    width: 38,
    height: 38,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(11),
    ),
    child: Icon(icon, color: Colors.white),
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final themeColors = context.appThemeColors;

    return SizedBox(
      width: 270,
      height: 246,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 230,
            height: 230,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.primary.withValues(alpha: 0.08),
            ),
          ),
          AnimatedBuilder(
            animation: _float,
            builder: (context, child) => Transform.translate(
              offset: Offset(0, -15 * _float.value),
              child: child,
            ),
            child: Container(
              width: 183,
              height: 208,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: colors.outlineVariant.withValues(alpha: 0.35),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x19000000),
                    blurRadius: 24,
                    offset: Offset(0, 9),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 35,
                        height: 35,
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.description_outlined,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 10),
                      _line(colors, 88),
                    ],
                  ),
                  const SizedBox(height: 26),
                  _line(colors, 144),
                  const SizedBox(height: 12),
                  _line(colors, 110),
                  const SizedBox(height: 12),
                  _line(colors, 75),
                  const Spacer(),
                  Icon(
                    Icons.verified_user_outlined,
                    color: colors.primaryContainer,
                    size: 29,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 18,
            right: 5,
            child: CircleAvatar(
              radius: 43,
              backgroundColor: themeColors.badgeBackground,
              child: Icon(Icons.search, color: colors.primary, size: 44),
            ),
          ),
          Positioned(
            top: 23,
            right: 3,
            child: _bubble(Icons.check, colors.primaryContainer),
          ),
          Positioned(
            bottom: 26,
            left: 4,
            child: _bubble(Icons.schedule, colors.primary),
          ),
        ],
      ),
    );
  }
}
