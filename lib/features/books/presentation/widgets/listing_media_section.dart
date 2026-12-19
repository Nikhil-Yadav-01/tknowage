import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/presentation/components/app_cached_network_image.dart';
import '../../domain/models/listing_form_data.dart';

/// Card-wrapped media picker supporting cover & gallery photos via
/// camera capture (`Take Photo`) or gallery selection (`From Gallery`).
class ListingMediaSection extends StatelessWidget {
  static const int maxGalleryImages = 5;
  static const int _maxBytes = 5 * 1024 * 1024;
  static const Set<String> _allowedExt = {'jpg', 'jpeg', 'png', 'webp'};

  final String? existingCoverUrl;
  final ListingImageUpload? pickedCover;
  final List<String> existingGalleryUrls;
  final List<ListingImageUpload> pickedGallery;
  final String? errorText;
  final bool enabled;
  final ValueChanged<ListingImageUpload> onCoverPicked;
  final VoidCallback onCoverRemoved;
  final ValueChanged<ListingImageUpload> onGalleryAdded;
  final ValueChanged<int> onExistingGalleryRemoved;
  final ValueChanged<int> onPickedGalleryRemoved;
  final ValueChanged<String?> onError;

  const ListingMediaSection({
    super.key,
    required this.existingCoverUrl,
    required this.pickedCover,
    required this.existingGalleryUrls,
    required this.pickedGallery,
    required this.errorText,
    required this.enabled,
    required this.onCoverPicked,
    required this.onCoverRemoved,
    required this.onGalleryAdded,
    required this.onExistingGalleryRemoved,
    required this.onPickedGalleryRemoved,
    required this.onError,
  });

  int get _totalGalleryCount =>
      existingGalleryUrls.length + pickedGallery.length;

  Future<void> _pick(
    BuildContext context, {
    required bool useCamera,
    required ValueChanged<ListingImageUpload> onSelected,
  }) async {
    try {
      onError(null);
      ListingImageUpload? upload;
      if (useCamera) {
        final XFile? file = await ImagePicker().pickImage(
          source: ImageSource.camera,
          imageQuality: 85,
          maxWidth: 1600,
        );
        if (file == null) return;
        final bytes = await file.readAsBytes();
        final name = file.name.trim().isNotEmpty
            ? file.name.trim()
            : 'book_photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
        upload = ListingImageUpload(bytes: bytes, fileName: name);
      } else {
        final PlatformFile? file = await FilePicker.pickFile(
          type: FileType.image,
          compressionQuality: 85,
        );
        if (file == null) return;
        final bytes = await file.readAsBytes();
        upload = ListingImageUpload(bytes: bytes, fileName: file.name);
      }

      if (upload.bytes.isEmpty) {
        onError('Selected image file is empty.');
        return;
      }
      if (upload.bytes.length > _maxBytes) {
        onError('Each image must be 5 MB or smaller.');
        return;
      }
      final idx = upload.fileName.lastIndexOf('.');
      if (idx >= 0 && idx < upload.fileName.length - 1) {
        final ext = upload.fileName.substring(idx + 1).toLowerCase();
        if (!_allowedExt.contains(ext)) {
          onError('Please choose a JPG, PNG, or WEBP photo.');
          return;
        }
      }
      onSelected(upload);
    } catch (_) {
      onError('Could not access photo. Please check permissions.');
    }
  }

  Future<void> _showGallerySourceSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Take Photo'),
                onTap: () {
                  AppNavigator.pop(sheetContext);
                  _pick(context, useCamera: true, onSelected: onGalleryAdded);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('From Gallery'),
                onTap: () {
                  AppNavigator.pop(sheetContext);
                  _pick(context, useCamera: false, onSelected: onGalleryAdded);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasCover =
        pickedCover != null || (existingCoverUrl?.trim().isNotEmpty ?? false);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant.withAlpha(70)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Book Photos',
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CoverPreview(
                pickedCover: pickedCover,
                existingCoverUrl: existingCoverUrl,
                onRemove: enabled && hasCover ? onCoverRemoved : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cover Image',
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Clear front-cover photos help readers pick your book faster.',
                      style: TextStyle(color: colors.outline, fontSize: 11),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        OutlinedButton.icon(
                          onPressed: enabled
                              ? () => _pick(
                                    context,
                                    useCamera: true,
                                    onSelected: onCoverPicked,
                                  )
                              : null,
                          icon: const Icon(Icons.camera_alt_outlined, size: 16),
                          label: const Text('Take Photo'),
                          style: OutlinedButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: enabled
                              ? () => _pick(
                                    context,
                                    useCamera: false,
                                    onSelected: onCoverPicked,
                                  )
                              : null,
                          icon: const Icon(
                            Icons.photo_library_outlined,
                            size: 16,
                          ),
                          label: const Text('From Gallery'),
                          style: OutlinedButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                'Gallery Photos ($_totalGalleryCount/$maxGalleryImages)',
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (_totalGalleryCount < maxGalleryImages)
                TextButton.icon(
                  onPressed:
                      enabled ? () => _showGallerySourceSheet(context) : null,
                  icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                  label: const Text('Add Photo'),
                ),
            ],
          ),
          if (_totalGalleryCount > 0) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 84,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (var i = 0; i < existingGalleryUrls.length; i++)
                    _GalleryThumb(
                      onRemove:
                          enabled ? () => onExistingGalleryRemoved(i) : null,
                      child: AppCachedNetworkImage(
                        imageUrl:
                            ApiEndpoints.resolveMediaUrl(existingGalleryUrls[i]),
                        placeholderColor: colors.surfaceContainer,
                      ),
                    ),
                  for (var i = 0; i < pickedGallery.length; i++)
                    _GalleryThumb(
                      onRemove:
                          enabled ? () => onPickedGalleryRemoved(i) : null,
                      child: Image.memory(
                        pickedGallery[i].bytes,
                        fit: BoxFit.cover,
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (errorText != null) ...[
            const SizedBox(height: 8),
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
      ),
    );
  }
}

class _CoverPreview extends StatelessWidget {
  final ListingImageUpload? pickedCover;
  final String? existingCoverUrl;
  final VoidCallback? onRemove;

  const _CoverPreview({
    required this.pickedCover,
    required this.existingCoverUrl,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget inner;
    if (pickedCover != null) {
      inner = Image.memory(pickedCover!.bytes, fit: BoxFit.cover);
    } else if (existingCoverUrl?.trim().isNotEmpty ?? false) {
      inner = AppCachedNetworkImage(
        imageUrl: ApiEndpoints.resolveMediaUrl(existingCoverUrl),
        placeholderColor: colors.surfaceContainer,
        fallbackBuilder: (_) =>
            Icon(Icons.menu_book_rounded, color: colors.outline, size: 32),
      );
    } else {
      inner = Icon(Icons.menu_book_rounded, color: colors.outline, size: 32);
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 82,
            height: 112,
            color: colors.surfaceContainer,
            child: inner,
          ),
        ),
        if (onRemove != null)
          Positioned(
            top: -6,
            right: -6,
            child: GestureDetector(
              onTap: onRemove,
              child: CircleAvatar(
                radius: 12,
                backgroundColor: colors.error,
                child: Icon(Icons.close_rounded, color: colors.onError, size: 14),
              ),
            ),
          ),
      ],
    );
  }
}

class _GalleryThumb extends StatelessWidget {
  final Widget child;
  final VoidCallback? onRemove;

  const _GalleryThumb({required this.child, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(width: 72, height: 84, child: child),
          ),
          if (onRemove != null)
            Positioned(
              top: 2,
              right: 2,
              child: GestureDetector(
                onTap: onRemove,
                child: CircleAvatar(
                  radius: 10,
                  backgroundColor: colors.error,
                  child: Icon(
                    Icons.close_rounded,
                    color: colors.onError,
                    size: 12,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
