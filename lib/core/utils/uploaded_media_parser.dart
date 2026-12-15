import '../network/api_endpoints.dart';

/// Shared helper for parsing uploaded media paths returned by
/// `POST /api/FileUploadDelete/upload-images` and normalizing `/images/...` URLs.
class UploadedMediaParser {
  UploadedMediaParser._();

  static const List<String> _stringKeys = <String>[
    'imageUrl',
    'url',
    'fileUrl',
    'filePath',
    'path',
    'image',
  ];

  static const List<String> _nestedKeys = <String>[
    'imageUrls',
    'urls',
    'files',
    'paths',
    'data',
  ];

  /// Recursively extracts the first non-empty uploaded image path/URL from
  /// dynamic backend upload responses (`String`, `List`, or envelope `Map`).
  static String? extractImageUrl(dynamic data) {
    if (data is String && data.trim().isNotEmpty) {
      return data.trim();
    }
    if (data is List) {
      for (final item in data) {
        final found = extractImageUrl(item);
        if (found != null) return found;
      }
      return null;
    }
    if (data is Map) {
      for (final key in _stringKeys) {
        final val = data[key];
        if (val is String && val.trim().isNotEmpty) {
          return val.trim();
        }
      }
      for (final listKey in _nestedKeys) {
        final nested = data[listKey];
        if (nested != null) {
          final found = extractImageUrl(nested);
          if (found != null) return found;
        }
      }
    }
    return null;
  }

  /// Strips [ApiEndpoints.baseUrl] when [rawUrl] points to our hosted `/images/`
  /// directory so `PUT`/`DELETE` calls pass the clean relative `/images/...` path.
  static String? toRelativeMediaPath(String? rawUrl) {
    final trimmed = rawUrl?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('${ApiEndpoints.baseUrl}/')) {
      return trimmed.substring(ApiEndpoints.baseUrl.length);
    }
    if (trimmed.startsWith('http://api.tknowage.in/')) {
      return trimmed.substring('http://api.tknowage.in'.length);
    }
    return trimmed;
  }
}
