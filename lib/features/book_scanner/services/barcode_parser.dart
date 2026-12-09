import 'dart:convert';

/// Parsed components extracted from a T9A QR code, barcode sticker, or URL.
class ParsedScanData {
  final String? orderId;
  final int? numericOrderId;
  final String? copyId;
  final int? orderItemId;
  final int? bookId;
  final int? listingId;
  final String rawCode;
  final String formatType;

  const ParsedScanData({
    this.orderId,
    this.numericOrderId,
    this.copyId,
    this.orderItemId,
    this.bookId,
    this.listingId,
    required this.rawCode,
    required this.formatType,
  });

  /// Best candidate string for `GET /api/ListerScan/scan/{code}`.
  String get lookupCode {
    final trimmedCopy = copyId?.trim() ?? '';
    if (trimmedCopy.isNotEmpty) return trimmedCopy;
    return rawCode.trim();
  }

  bool get hasOrderOrCopy =>
      (orderId?.isNotEmpty ?? false) ||
      (copyId?.isNotEmpty ?? false) ||
      orderItemId != null ||
      rawCode.trim().isNotEmpty;
}

/// Parses physical book QR codes and barcodes across the devised T9A formats:
/// 1. Standard T9A sticker: `TKNW-ORD-20814-123` or `TKNW-ORD-20814-TK-000123`
/// 2. JSON QR: `{"orderId": "ORD-20814", "copyId": "TK-000123"}`
/// 3. URL QR: `https://tknowage.com/verify?orderId=...&copyId=...` or `/scan/{code}`
/// 4. Direct code / ID / ISBN-13 string (`ORD-20814`, `TK-000123`, generated copy code)
class BarcodeParser {
  BarcodeParser._();

  static final RegExp _tknwPattern = RegExp(
    r'^(?:TKNW|TKW)[-_](?:ORD[-_]?(\d+)|([A-Z]+-\d+))[-_](.+)$',
    caseSensitive: false,
  );
  static final RegExp _orderIdPattern = RegExp(
    r'^(?:ORD[-_]?|#)?(\d{1,12})$',
    caseSensitive: false,
  );
  static final RegExp _copyIdPattern = RegExp(
    r'^(?:TK|CPY)[-_]?([A-Z0-9-]+)$',
    caseSensitive: false,
  );
  static final RegExp _isbnPattern = RegExp(r'^97[89]\d{10}$');

  static ParsedScanData parse(String rawValue) {
    final code = rawValue.trim();
    if (code.isEmpty) {
      return const ParsedScanData(rawCode: '', formatType: 'EMPTY');
    }

    // 1. JSON QR payload
    if (code.startsWith('{') && code.endsWith('}')) {
      final parsedJson = _tryParseJson(code);
      if (parsedJson != null) return parsedJson;
    }

    // 2. URL QR payload
    if (code.startsWith('http://') ||
        code.startsWith('https://') ||
        code.startsWith('tknowage://')) {
      final parsedUri = _tryParseUri(code);
      if (parsedUri != null) return parsedUri;
    }

    // 3. TKNOWAGE standard sticker (`TKNW-ORD-20814-123` / `TKNW-ORD-20814-TK-000123`)
    final stickerMatch = _tknwPattern.firstMatch(code);
    if (stickerMatch != null) {
      final numericDigits = stickerMatch.group(1);
      final prefixedOrd = stickerMatch.group(2);
      final suffixCopy = stickerMatch.group(3)?.trim() ?? '';
      final normalizedOrderId = numericDigits != null
          ? 'ORD-$numericDigits'
          : prefixedOrd?.toUpperCase();
      final itemIdIfNumeric = int.tryParse(suffixCopy);

      return ParsedScanData(
        orderId: normalizedOrderId,
        numericOrderId:
            numericDigits != null ? int.tryParse(numericDigits) : null,
        copyId: suffixCopy.isNotEmpty ? suffixCopy : code,
        orderItemId: itemIdIfNumeric,
        rawCode: code,
        formatType: 'TKNOWAGE_STICKER',
      );
    }

    // 4. Direct Order ID (`ORD-20814`, `#20814`, `20814`)
    final orderMatch = _orderIdPattern.firstMatch(code);
    if (orderMatch != null) {
      final digits = orderMatch.group(1)!;
      final parsedNum = int.tryParse(digits);
      // 13-digit ISBN begins with 978/979; treat separately.
      if (!_isbnPattern.hasMatch(code)) {
        return ParsedScanData(
          orderId: 'ORD-$digits',
          numericOrderId: parsedNum,
          copyId: code,
          rawCode: code,
          formatType: 'DIRECT_ORDER_ID',
        );
      }
    }

    // 5. Publisher ISBN-13 / EAN-13 barcode
    if (_isbnPattern.hasMatch(code)) {
      return ParsedScanData(
        copyId: code,
        rawCode: code,
        formatType: 'ISBN_BARCODE',
      );
    }

    // 6. Direct Copy prefix (`TK-000123`, `CPY-123`)
    if (_copyIdPattern.hasMatch(code)) {
      return ParsedScanData(
        copyId: code.toUpperCase(),
        rawCode: code,
        formatType: 'DIRECT_COPY_ID',
      );
    }

    // 7. Generic printed copy/QR token (e.g. UUID or server-generated alphanumeric copy code)
    return ParsedScanData(
      copyId: code,
      rawCode: code,
      formatType: 'PRINTED_COPY_CODE',
    );
  }

  static ParsedScanData? _tryParseJson(String code) {
    try {
      final decoded = jsonDecode(code);
      if (decoded is! Map<String, dynamic>) return null;

      final rawOrder = _firstString(
        decoded,
        const ['orderId', 'orderNo', 'orderNumber', 'order_id'],
      );
      final rawCopy = _firstString(
        decoded,
        const ['copyId', 'copyCode', 'code', 'qrCode', 'copy_id'],
      );
      final orderItemId = _firstInt(
        decoded,
        const ['orderItemId', 'order_item_id', 'itemId'],
      );
      final bookId = _firstInt(decoded, const ['bookId', 'book_id']);
      final listingId = _firstInt(decoded, const ['listingId', 'listing_id']);

      final normalized = _normalizeOrder(rawOrder);
      return ParsedScanData(
        orderId: normalized.$1,
        numericOrderId: normalized.$2,
        copyId: rawCopy ?? code,
        orderItemId: orderItemId,
        bookId: bookId,
        listingId: listingId,
        rawCode: code,
        formatType: 'JSON_QR',
      );
    } catch (_) {
      return null;
    }
  }

  static ParsedScanData? _tryParseUri(String code) {
    try {
      final uri = Uri.parse(code);
      final params = uri.queryParameters;

      final rawOrder = params['orderId'] ??
          params['orderNo'] ??
          params['order'] ??
          params['ord'];
      var rawCopy = params['copyId'] ??
          params['copyCode'] ??
          params['code'] ??
          params['qr'];

      if ((rawCopy == null || rawCopy.isEmpty) && uri.pathSegments.isNotEmpty) {
        final scanIdx = uri.pathSegments.indexWhere(
          (s) => s.toLowerCase() == 'scan' || s.toLowerCase() == 'verify',
        );
        if (scanIdx != -1 && scanIdx + 1 < uri.pathSegments.length) {
          rawCopy = uri.pathSegments[scanIdx + 1];
        } else if (rawOrder == null && uri.pathSegments.last.isNotEmpty) {
          rawCopy = uri.pathSegments.last;
        }
      }

      final normalized = _normalizeOrder(rawOrder);
      final orderItemId = int.tryParse(params['orderItemId'] ?? '');
      final bookId = int.tryParse(params['bookId'] ?? '');
      final listingId = int.tryParse(params['listingId'] ?? '');

      if (normalized.$1 == null &&
          (rawCopy == null || rawCopy.isEmpty) &&
          orderItemId == null) {
        return null;
      }

      return ParsedScanData(
        orderId: normalized.$1,
        numericOrderId: normalized.$2,
        copyId: (rawCopy != null && rawCopy.isNotEmpty) ? rawCopy : code,
        orderItemId: orderItemId,
        bookId: bookId,
        listingId: listingId,
        rawCode: code,
        formatType: 'URL_QR',
      );
    } catch (_) {
      return null;
    }
  }

  static (String?, int?) _normalizeOrder(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return (null, null);
    final match = _orderIdPattern.firstMatch(trimmed);
    if (match != null) {
      final digits = match.group(1)!;
      return ('ORD-$digits', int.tryParse(digits));
    }
    final upper = trimmed.toUpperCase();
    final digitsOnly = RegExp(r'\d+').firstMatch(upper)?.group(0);
    return (upper, digitsOnly != null ? int.tryParse(digitsOnly) : null);
  }

  static String? _firstString(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      final value = map[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }
    return null;
  }

  static int? _firstInt(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      final value = map[key];
      if (value is int) return value;
      if (value != null) {
        final parsed = int.tryParse(value.toString().trim());
        if (parsed != null) return parsed;
      }
    }
    return null;
  }
}
