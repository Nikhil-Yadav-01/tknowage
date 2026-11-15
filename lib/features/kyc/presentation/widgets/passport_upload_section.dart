import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class PassportUploadSection extends StatelessWidget {
  final PlatformFile? selectedFile;
  final bool isPicking;
  final VoidCallback onPickDocument;

  const PassportUploadSection({
    super.key,
    required this.selectedFile,
    required this.isPicking,
    required this.onPickDocument,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final themeColors = context.appThemeColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Front Page Upload',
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
            height: 225,
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.primaryContainer, width: 2),
            ),
            child: isPicking
                ? Center(
                    child: CircularProgressIndicator(color: colors.primary),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 33,
                        backgroundColor: colors.primaryContainer.withValues(
                          alpha: 0.2,
                        ),
                        child: Icon(
                          selectedFile == null
                              ? Icons.photo_camera_outlined
                              : Icons.check_circle_outline,
                          color: colors.primary,
                          size: 35,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          selectedFile?.name ?? 'Tap to capture or upload',
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colors.onSurface,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        selectedFile == null
                            ? 'JPG, PNG or PDF (Max 5MB)'
                            : 'Document selected • Tap to change',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: themeColors.accentInfoBanner,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 20,
                color: colors.secondary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Ensure all four corners of the page '
                  'are visible and the text is clearly '
                  'legible without glare.',
                  style: TextStyle(
                    color: themeColors.accentInfoText,
                    fontSize: 12,
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
