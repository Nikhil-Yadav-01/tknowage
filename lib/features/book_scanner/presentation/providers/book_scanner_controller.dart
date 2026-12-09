import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/book_scanner_provider.dart';
import '../../domain/models/scan_mode.dart';
import '../../domain/models/scanned_book_order.dart';
import '../../domain/repositories/order_verification_service.dart';

/// Query argument for opening the QR/barcode verification flow.
class BookScannerQuery {
  final BookScanMode mode;
  final String? expectedOrderId;
  final String? bookTitleHint;

  const BookScannerQuery({
    this.mode = BookScanMode.auto,
    this.expectedOrderId,
    this.bookTitleHint,
  });
}

/// Query argument for opening [VerifyOrderScreen].
class VerifyOrderQuery {
  final ScannedBookOrder order;
  final BookScanMode mode;

  const VerifyOrderQuery({
    required this.order,
    required this.mode,
  });
}

/// Query argument for opening [BookReceivedScreen].
class BookScanSuccessQuery {
  final ScannedBookOrder order;
  final BookScanMode completedMode;

  const BookScanSuccessQuery({
    required this.order,
    required this.completedMode,
  });
}

/// Riverpod controller coordinating code verification and delivery/return confirmation.
class BookScannerController extends AutoDisposeAsyncNotifier<ScannedBookOrder?> {
  OrderVerificationService get _service => ref.read(orderVerificationServiceProvider);

  @override
  Future<ScannedBookOrder?> build() async => null;

  Future<ScannedBookOrder> verifyCode(
    String rawCode, {
    String? expectedOrderId,
    BookScanMode mode = BookScanMode.auto,
  }) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => _service.verifyScannedCode(
        rawCode,
        expectedOrderId: expectedOrderId,
        mode: mode,
      ),
    );
    state = result;
    return result.requireValue;
  }

  Future<ScannedBookOrder> confirmAction(
    ScannedBookOrder order, {
    required BookScanMode actionMode,
    String? remarks,
  }) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() {
      if (actionMode.isReturn) {
        return _service.confirmBookReturned(order, remarks: remarks);
      }
      return _service.confirmBookReceived(order, remarks: remarks);
    });
    state = result;
    return result.requireValue;
  }
}

final bookScannerControllerProvider =
    AsyncNotifierProvider.autoDispose<BookScannerController, ScannedBookOrder?>(
  BookScannerController.new,
);
