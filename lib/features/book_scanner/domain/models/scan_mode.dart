/// Action mode for book QR / barcode verification flow.
enum BookScanMode {
  /// Automatically infers Receive vs Return from order/copy status and offers
  /// a manual choice if needed (used when opened from Home search bar).
  auto,

  /// Confirms book receipt / delivery (`POST scan-out` & `delivered`).
  receive,

  /// Confirms book return (`POST scan-in` & `returned`).
  returnBook;

  bool get isReceive => this == BookScanMode.receive;
  bool get isReturn => this == BookScanMode.returnBook;
}
