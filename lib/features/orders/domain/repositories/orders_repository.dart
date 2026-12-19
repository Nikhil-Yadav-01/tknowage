import '../../../../core/network/api_client.dart';
import '../models/user_order.dart';

/// Contract for loading combined user orders (purchases, rentals, and
/// memberships) and buyer invoice breakdowns.
abstract class OrdersRepository {
  Future<UserOrdersFeedData> getMyOrders({
    String? filter,
    String? query,
  });

  Future<OrderInvoiceDetails?> getOrderInvoice(int orderId);

  Future<DownloadedFile> downloadOrderInvoice(int orderId);

  Future<DownloadedFile> downloadMembershipInvoice(String purchaseNo);
}
