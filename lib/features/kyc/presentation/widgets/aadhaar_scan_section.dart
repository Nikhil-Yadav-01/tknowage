import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class AadhaarScanSection extends StatelessWidget {
  final bool frontCaptured;
  final bool backCaptured;
  final ValueChanged<String> onScan;

  const AadhaarScanSection({
    super.key,
    required this.frontCaptured,
    required this.backCaptured,
    required this.onScan,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Physical Card Scan',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: colors.primary,
          ),
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 410) {
              return Column(
                children: [
                  _scanTile(context, 'front', frontCaptured),
                  const SizedBox(height: 12),
                  _scanTile(context, 'back', backCaptured),
                ],
              );
            }

            return Row(
              children: [
                Expanded(child: _scanTile(context, 'front', frontCaptured)),
                const SizedBox(width: 12),
                Expanded(child: _scanTile(context, 'back', backCaptured)),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _scanTile(BuildContext context, String side, bool captured) {
    final colors = context.colors;

    return InkWell(
      onTap: () => onScan(side),
      borderRadius: BorderRadius.circular(13),
      child: Container(
        width: double.infinity,
        height: 148,
        decoration: BoxDecoration(
          color: colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: captured ? colors.primary : colors.outlineVariant,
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
              color: captured ? colors.primary : colors.outline,
            ),
            const SizedBox(height: 10),
            Text(
              captured
                  ? '${side == 'front' ? 'Front' : 'Back'} Image Selected'
                  : 'Upload ${side == 'front' ? 'Front' : 'Back'} Side',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: captured ? colors.primary : colors.outline,
              ),
            ),
            if (captured)
              Text(
                'Tap to replace image',
                style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
              ),
          ],
        ),
      ),
    );
  }
}
