import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/presentation/components/app_cached_network_image.dart';

/// Interactive avatar preview with camera capture, gallery pick, and remove actions.
class ProfileAvatarPicker extends StatelessWidget {
  final Uint8List? pickedBytes;
  final String initialImageUrl;
  final bool removed;
  final bool busy;
  final String? errorText;
  final VoidCallback onTakePhoto;
  final VoidCallback onPickFromGallery;
  final VoidCallback onRemovePhoto;

  const ProfileAvatarPicker({
    super.key,
    required this.pickedBytes,
    required this.initialImageUrl,
    required this.removed,
    required this.busy,
    required this.errorText,
    required this.onTakePhoto,
    required this.onPickFromGallery,
    required this.onRemovePhoto,
  });

  bool get _hasActivePhoto =>
      !removed && (pickedBytes != null || initialImageUrl.trim().isNotEmpty);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget preview;
    if (pickedBytes != null) {
      preview = Image.memory(pickedBytes!, fit: BoxFit.cover);
    } else if (!removed && initialImageUrl.trim().isNotEmpty) {
      preview = AppCachedNetworkImage(
        imageUrl: initialImageUrl,
        placeholderColor: colors.surfaceContainer,
        fallbackBuilder: (_) =>
            Icon(Icons.person_rounded, color: colors.primary, size: 42),
      );
    } else {
      preview = Icon(Icons.person_rounded, color: colors.primary, size: 42);
    }

    return Column(
      children: [
        GestureDetector(
          onTap: busy ? null : onPickFromGallery,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              CircleAvatar(
                radius: 42,
                backgroundColor: colors.surfaceContainer,
                child: ClipOval(
                  child: SizedBox(width: 84, height: 84, child: preview),
                ),
              ),
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: colors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.surface, width: 2),
                  ),
                  child: Icon(
                    Icons.add_a_photo_outlined,
                    size: 15,
                    color: colors.onPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            OutlinedButton.icon(
              onPressed: busy ? null : onTakePhoto,
              icon: const Icon(Icons.camera_alt_outlined, size: 17),
              label: const Text('Take Photo'),
              style: OutlinedButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: busy ? null : onPickFromGallery,
              icon: const Icon(Icons.photo_library_outlined, size: 17),
              label: const Text('From Gallery'),
              style: OutlinedButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            if (_hasActivePhoto)
              TextButton(
                onPressed: busy ? null : onRemovePhoto,
                child: Text('Remove', style: TextStyle(color: colors.error)),
              ),
          ],
        ),
        if (errorText != null) ...[
          const SizedBox(height: 4),
          Text(
            errorText!,
            style: TextStyle(
              color: colors.error,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}
