import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';

/// Interactive avatar preview with gallery pick and remove actions.
class ProfileAvatarPicker extends StatelessWidget {
  final Uint8List? pickedBytes;
  final String initialImageUrl;
  final bool removed;
  final bool busy;
  final String? errorText;
  final VoidCallback onPickPhoto;
  final VoidCallback onRemovePhoto;

  const ProfileAvatarPicker({
    super.key,
    required this.pickedBytes,
    required this.initialImageUrl,
    required this.removed,
    required this.busy,
    required this.errorText,
    required this.onPickPhoto,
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
      preview = Image.network(
        initialImageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) =>
            Icon(Icons.person_rounded, color: colors.primary, size: 42),
      );
    } else {
      preview = Icon(Icons.person_rounded, color: colors.primary, size: 42);
    }

    return Column(
      children: [
        GestureDetector(
          onTap: busy ? null : onPickPhoto,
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
                    Icons.photo_library_outlined,
                    size: 15,
                    color: colors.onPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton.icon(
              onPressed: busy ? null : onPickPhoto,
              icon: const Icon(Icons.upload_outlined, size: 17),
              label: Text(_hasActivePhoto ? 'Change Photo' : 'Upload Photo'),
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
