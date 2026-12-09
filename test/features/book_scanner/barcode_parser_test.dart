import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/features/book_scanner/services/barcode_parser.dart';

void main() {
  group('BarcodeParser', () {
    test('parses standard TKNW sticker barcode with numeric suffix', () {
      final parsed = BarcodeParser.parse('TKNW-ORD-20814-123');

      expect(parsed.formatType, 'TKNOWAGE_STICKER');
      expect(parsed.orderId, 'ORD-20814');
      expect(parsed.numericOrderId, 20814);
      expect(parsed.copyId, '123');
      expect(parsed.orderItemId, 123);
      expect(parsed.lookupCode, '123');
    });

    test('parses standard TKNW sticker barcode with alphanumeric copy ID', () {
      final parsed = BarcodeParser.parse('TKNW-ORD-20814-TK-000123');

      expect(parsed.formatType, 'TKNOWAGE_STICKER');
      expect(parsed.orderId, 'ORD-20814');
      expect(parsed.numericOrderId, 20814);
      expect(parsed.copyId, 'TK-000123');
      expect(parsed.lookupCode, 'TK-000123');
    });

    test('parses JSON QR payload', () {
      final parsed = BarcodeParser.parse(
        '{"orderId":"20814","copyId":"CPY-991","orderItemId":42,"bookId":7}',
      );

      expect(parsed.formatType, 'JSON_QR');
      expect(parsed.orderId, 'ORD-20814');
      expect(parsed.numericOrderId, 20814);
      expect(parsed.copyId, 'CPY-991');
      expect(parsed.orderItemId, 42);
      expect(parsed.bookId, 7);
    });

    test('parses verify URL QR with query params', () {
      final parsed = BarcodeParser.parse(
        'https://tknowage.com/verify?orderId=ORD-502&copyId=TK-55&orderItemId=9',
      );

      expect(parsed.formatType, 'URL_QR');
      expect(parsed.orderId, 'ORD-502');
      expect(parsed.numericOrderId, 502);
      expect(parsed.copyId, 'TK-55');
      expect(parsed.orderItemId, 9);
    });

    test('parses URL QR with /scan/{code} path', () {
      final parsed = BarcodeParser.parse('https://tknowage.in/scan/COPY-XYZ-1');

      expect(parsed.formatType, 'URL_QR');
      expect(parsed.copyId, 'COPY-XYZ-1');
      expect(parsed.lookupCode, 'COPY-XYZ-1');
    });

    test('parses direct Order ID, Copy ID, ISBN-13, and printed copy code', () {
      final directOrder = BarcodeParser.parse('ORD-7788');
      expect(directOrder.formatType, 'DIRECT_ORDER_ID');
      expect(directOrder.numericOrderId, 7788);

      final directCopy = BarcodeParser.parse('tk-0042');
      expect(directCopy.formatType, 'DIRECT_COPY_ID');
      expect(directCopy.copyId, 'TK-0042');

      final isbn = BarcodeParser.parse('9780143452126');
      expect(isbn.formatType, 'ISBN_BARCODE');
      expect(isbn.copyId, '9780143452126');

      final printed = BarcodeParser.parse('T9A-PRINT-COPY-99A');
      expect(printed.formatType, 'PRINTED_COPY_CODE');
      expect(printed.lookupCode, 'T9A-PRINT-COPY-99A');
    });

    test('returns EMPTY format when code is blank', () {
      final empty = BarcodeParser.parse('   ');
      expect(empty.formatType, 'EMPTY');
      expect(empty.hasOrderOrCopy, isFalse);
    });
  });
}
