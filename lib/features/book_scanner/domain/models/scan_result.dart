/// Represents a raw scan payload captured from a barcode/QR camera or typed manually.
class ScanResult {
  final String rawCode;
  final DateTime scannedAt;
  final String? formatName;

  const ScanResult({
    required this.rawCode,
    required this.scannedAt,
    this.formatName,
  });

  ScanResult copyWith({
    String? rawCode,
    DateTime? scannedAt,
    String? formatName,
  }) {
    return ScanResult(
      rawCode: rawCode ?? this.rawCode,
      scannedAt: scannedAt ?? this.scannedAt,
      formatName: formatName ?? this.formatName,
    );
  }
}
