import '../models/scan_mode.dart';
import '../models/scanned_book_order.dart';

/// Repository contract for verifying printed book QR/barcodes and confirming
/// receipt or return transitions on the backend.
abstract class OrderVerificationService {
  /// Resolves a scanned or manually typed QR/barcode against the backend.
  Future<ScannedBookOrder> verifyScannedCode(
    String rawCode, {
    String? expectedOrderId,
    BookScanMode mode = BookScanMode.auto,
  });

  /// Confirms delivery / receipt (`scan-out` + `delivered`) for [order].
  Future<ScannedBookOrder> confirmBookReceived(
    ScannedBookOrder order, {
    String? remarks,
  });

  /// Confirms return (`scan-in` + `returned`) for [order].
  Future<ScannedBookOrder> confirmBookReturned(
    ScannedBookOrder order, {
    String? remarks,
  });
}
