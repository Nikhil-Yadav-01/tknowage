import 'dart:typed_data';

/// Immutable pure-Dart image payload selected from gallery/files for upload.
class ProfileImageUpload {
  final Uint8List bytes;
  final String fileName;
  final String? mimeType;

  const ProfileImageUpload({
    required this.bytes,
    required this.fileName,
    this.mimeType,
  });
}
