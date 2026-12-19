import '../../../../core/errors/app_failure.dart';
import 'dart:typed_data';

import '../../../../core/network/api_client.dart';
import '../../domain/models/user_order.dart';
import '../../domain/repositories/orders_repository.dart';

/// Mock implementation of [OrdersRepository] for widget tests and demos.
class MockOrdersRepository implements OrdersRepository {
  final Duration simulatedDelay;
  final bool shouldThrow;
  final List<UserOrder>? initialOrders;

  MockOrdersRepository({
    this.simulatedDelay = Duration.zero,
    this.shouldThrow = false,
    this.initialOrders,
  });

  static final List<UserOrder> defaultOrders = [
    UserOrder(
      id: 'ord-1001',
      orderId: 1001,
      orderNo: 'ORD-2026-1001',
      category: OrderCategory.purchase,
      statusLabel: 'Delivered',
      lifecycleBucket: OrderLifecycleBucket.completed,
      createdAt: DateTime(2026, 4, 12),
      totalAmount: 499,
      paymentMode: 'Online (Razorpay)',
      paymentStatus: 'Paid',
      deliveryAddress: '221B MG Road, Bengaluru',
      items: const [
        UserOrderLineItem(
          listingId: 101,
          title: 'Clean Code',
          subtitle: 'Robert C. Martin',
          isRental: false,
          quantity: 1,
          unitPrice: 499,
          subtotal: 499,
        ),
      ],
    ),
    UserOrder(
      id: 'ord-1002',
      orderId: 1002,
      orderNo: 'ORD-2026-1002',
      category: OrderCategory.rental,
      statusLabel: 'Active',
      lifecycleBucket: OrderLifecycleBucket.active,
      createdAt: DateTime(2026, 4, 14),
      totalAmount: 180,
      paymentMode: 'Online (Razorpay)',
      paymentStatus: 'Paid',
      items: const [
        UserOrderLineItem(
          listingId: 102,
          title: 'Atomic Habits',
          subtitle: 'James Clear',
          isRental: true,
          quantity: 1,
          rentalDays: 14,
          unitPrice: 12,
          subtotal: 180,
        ),
      ],
    ),
    UserOrder(
      id: 'mem-1003',
      orderId: 1003,
      orderNo: 'MEM-2026-1003',
      category: OrderCategory.membership,
      statusLabel: 'Completed',
      lifecycleBucket: OrderLifecycleBucket.completed,
      createdAt: DateTime(2026, 4, 10),
      totalAmount: 299,
      paymentMode: 'Online (Razorpay)',
      paymentStatus: 'Paid',
      items: const [
        UserOrderLineItem(
          title: 'Scholar Monthly Plan',
          subtitle: '30 days validity',
          unitPrice: 299,
          subtotal: 299,
        ),
      ],
    ),
    UserOrder(
      id: 'ord-1004',
      orderId: 1004,
      orderNo: 'ORD-2026-1004',
      category: OrderCategory.purchase,
      statusLabel: 'Cancelled',
      lifecycleBucket: OrderLifecycleBucket.cancelled,
      createdAt: DateTime(2026, 4, 5),
      totalAmount: 350,
      paymentMode: 'Cash on Delivery',
      items: const [
        UserOrderLineItem(
          listingId: 104,
          title: 'Design Patterns',
          subtitle: 'GoF',
          isRental: false,
          unitPrice: 350,
          subtotal: 350,
        ),
      ],
    ),
  ];

  @override
  Future<UserOrdersFeedData> getMyOrders({
    String? filter,
    String? query,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow) {
      throw const ServerFailure('Unable to load orders.');
    }
    return UserOrdersFeedData(
      orders: List.of(initialOrders ?? defaultOrders),
      selectedFilter: filter ?? 'All',
      searchQuery: query ?? '',
    );
  }

  @override
  Future<OrderInvoiceDetails?> getOrderInvoice(int orderId) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    return OrderInvoiceDetails(
      orderId: orderId,
      invoiceNo: 'INV-$orderId',
      subtotal: 450,
      taxAmount: 49,
      totalAmount: 499,
    );
  }

  @override
  Future<DownloadedFile> downloadOrderInvoice(int orderId) async {
    return DownloadedFile(
      bytes: Uint8List.fromList('%PDF-1.4 Mock Invoice $orderId'.codeUnits),
      contentType: 'application/pdf',
      fileName: 'invoice_$orderId.pdf',
    );
  }

  @override
  Future<DownloadedFile> downloadMembershipInvoice(String purchaseNo) async {
    return DownloadedFile(
      bytes: Uint8List.fromList('%PDF-1.4 Mock Membership $purchaseNo'.codeUnits),
      contentType: 'application/pdf',
      fileName: 'membership_$purchaseNo.pdf',
    );
  }
}
