import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/utils/app_formatters.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../core/utils/invoice_downloader.dart';
import '../../data/repositories/orders_repository_provider.dart';
import '../../domain/models/user_order.dart';
import 'order_status_badge.dart';

/// Opens a modal bottom sheet displaying line items, invoice summary, and navigation shortcuts.
Future<void> showOrderDetailsSheet(BuildContext context, UserOrder order) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => OrderDetailsSheet(order: order, parentContext: context),
    );

class OrderDetailsSheet extends ConsumerStatefulWidget {
  final UserOrder order;
  final BuildContext parentContext;

  const OrderDetailsSheet({
    super.key,
    required this.order,
    required this.parentContext,
  });

  @override
  ConsumerState<OrderDetailsSheet> createState() => _OrderDetailsSheetState();
}

class _OrderDetailsSheetState extends ConsumerState<OrderDetailsSheet> {
  Future<OrderInvoiceDetails?>? _invoiceFuture;
  bool _isDownloadingInvoice = false;

  @override
  void initState() {
    super.initState();
    final id = widget.order.orderId;
    if (id != null &&
        id > 0 &&
        widget.order.category != OrderCategory.membership &&
        widget.order.canDownloadInvoice) {
      _invoiceFuture = ref.read(ordersRepositoryProvider).getOrderInvoice(id);
    }
  }

  Future<void> _downloadInvoice() async {
    if (_isDownloadingInvoice) return;
    final order = widget.order;
    final repo = ref.read(ordersRepositoryProvider);
    final parentCtx = widget.parentContext;
    final isMembership = order.category == OrderCategory.membership;
    final fallbackName = isMembership
        ? 'invoice_${order.orderNo}'
        : 'invoice_${order.orderNo.isNotEmpty ? order.orderNo : order.orderId}';

    _isDownloadingInvoice = true;
    AppNavigator.pop(context);
    if (!parentCtx.mounted) return;
    await InvoiceDownloader.runInvoiceDownload(
      parentCtx,
      fallbackFileName: fallbackName,
      fetcher: () => isMembership
          ? repo.downloadMembershipInvoice(order.orderNo)
          : repo.downloadOrderInvoice(order.orderId!),
    );
  }

  void _openItemTarget(UserOrderLineItem item) {
    AppNavigator.pop(context);
    if (widget.order.category == OrderCategory.membership) {
      AppNavigator.toMembershipPlans(widget.parentContext);
      return;
    }
    if (item.isRental) {
      if (widget.order.lifecycleBucket == OrderLifecycleBucket.completed) {
        AppNavigator.toPastRentalDetails(
          widget.parentContext,
          bookTitle: item.title,
          imageUrl: item.coverImageUrl ?? '',
          returnedDate: widget.order.statusLabel,
          totalPaid: item.formattedSubtotal,
        );
      } else {
        AppNavigator.toActiveRentalDetails(
          widget.parentContext,
          rentalId: widget.order.orderNo,
        );
      }
      return;
    }
    if (item.listingId > 0) {
      AppNavigator.toBookDetails(
        widget.parentContext,
        listingId: item.listingId,
        bookTitle: item.title,
        author: item.subtitle,
        buyPrice: item.unitPrice > 0 ? item.unitPrice : null,
        coverImageUrl: item.coverImageUrl,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final order = widget.order;
    final dateText = order.createdAt != null
        ? DateFormat('dd MMM yyyy, hh:mm a').format(order.createdAt!)
        : null;

    return SafeArea(
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.82),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Order #${order.orderNo}',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: colors.onSurface)),
                  ),
                  OrderStatusBadge(
                      label: order.statusLabel, bucket: order.lifecycleBucket),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OrderCategoryBadge(category: order.category),
                  if (dateText != null)
                    Text(dateText,
                        style: TextStyle(
                            fontSize: 12, color: colors.onSurfaceVariant)),
                ],
              ),
              if (order.deliveryAddress != null &&
                  order.deliveryAddress!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text('Delivery Address',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: colors.onSurfaceVariant)),
                const SizedBox(height: 2),
                Text(order.deliveryAddress!,
                    style: TextStyle(fontSize: 13.5, color: colors.onSurface)),
              ],
              const SizedBox(height: 14),
              Text('Items (${order.items.length})',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: colors.onSurfaceVariant)),
              const SizedBox(height: 6),
              ...order.items.map((item) {
                final canOpen = order.category == OrderCategory.membership ||
                    item.isRental ||
                    item.listingId > 0;
                return OrderLineItemTile(
                  order: order,
                  item: item,
                  onTap: canOpen ? () => _openItemTarget(item) : null,
                );
              }),
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                      order.paymentMode.isNotEmpty
                          ? 'Total (${order.paymentMode})'
                          : 'Order Total',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: colors.onSurface)),
                  Text(order.formattedTotal,
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                          color: colors.primary)),
                ],
              ),
              if (_invoiceFuture != null)
                FutureBuilder<OrderInvoiceDetails?>(
                  future: _invoiceFuture,
                  builder: (context, snapshot) {
                    final inv = snapshot.data;
                    if (inv == null) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        'Invoice: ${inv.invoiceNo ?? '#${inv.orderId}'} • Tax ${AppFormatters.rupee(inv.taxAmount)}',
                        style: TextStyle(
                            fontSize: 12, color: colors.onSurfaceVariant),
                      ),
                    );
                  },
                ),
              if (order.canDownloadInvoice) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _isDownloadingInvoice ? null : _downloadInvoice,
                    icon: _isDownloadingInvoice
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.download_rounded, size: 18),
                    label: Text(
                      _isDownloadingInvoice
                          ? 'Downloading...'
                          : 'Download Invoice',
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
