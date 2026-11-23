import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class PanUploadSection extends StatelessWidget {
  final String? documentName;
  final bool isPicking;
  final VoidCallback onPickDocument;
  final VoidCallback onSimulateCapture;

  const PanUploadSection({
    super.key,
    required this.documentName,
    required this.isPicking,
    required this.onPickDocument,
    required this.onSimulateCapture,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bool hasFile = documentName != null && documentName!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PAN Card Photo Upload',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: isPicking ? null : onPickDocument,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: double.infinity,
            height: 180,
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: hasFile ? colors.primary : colors.primaryContainer,
                width: 2,
              ),
            ),
            child: isPicking
                ? Center(
                    child: CircularProgressIndicator(color: colors.primary),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        hasFile
                            ? Icons.check_circle_outline_rounded
                            : Icons.credit_card_outlined,
                        size: 46,
                        color: hasFile ? colors.primary : colors.onSurfaceVariant,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        hasFile ? documentName! : 'Upload PAN Card Front Image',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: hasFile ? colors.primary : colors.onSurface,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        hasFile
                            ? 'Tap to change photo'
                            : 'Supports JPG, PNG, PDF up to 5MB',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: onSimulateCapture,
            icon: const Icon(Icons.camera_alt_outlined, size: 16),
            label: const Text('Simulate Camera Capture'),
            style: TextButton.styleFrom(foregroundColor: colors.primary),
          ),
        ),
      ],
    );
  }
}
