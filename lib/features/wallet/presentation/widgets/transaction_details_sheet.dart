import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../core/utils/invoice_downloader.dart';
import '../../data/repositories/wallet_repository_provider.dart';
import 'transaction_details_card.dart';
import 'wallet_models.dart';

/// Displays full details for a selected [WalletScreenTransaction] in a modal sheet.
Future<void> showTransactionDetailsSheet(
  BuildContext context,
  WalletScreenTransaction transaction,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => _TransactionDetailsSheet(
      transaction: transaction,
      parentContext: context,
    ),
  );
}

class _TransactionDetailsSheet extends ConsumerStatefulWidget {
  final WalletScreenTransaction transaction;
  final BuildContext parentContext;

  const _TransactionDetailsSheet({
    required this.transaction,
    required this.parentContext,
  });

  @override
  ConsumerState<_TransactionDetailsSheet> createState() =>
      _TransactionDetailsSheetState();
}

class _TransactionDetailsSheetState
    extends ConsumerState<_TransactionDetailsSheet> {
  bool _isDownloading = false;

  Future<void> _downloadInvoice() async {
    final txn = widget.transaction;
    if (_isDownloading || !txn.canDownloadInvoice) return;
    final repo = ref.read(walletRepositoryProvider);
    final parentCtx = widget.parentContext;
    final orderId = txn.invoiceOrderId!;
    final prefix = txn.isSellerInvoice ? 'seller_invoice' : 'invoice';

    _isDownloading = true;
    AppNavigator.pop(context);
    if (!parentCtx.mounted) return;
    await InvoiceDownloader.runInvoiceDownload(
      parentCtx,
      fallbackFileName: '${prefix}_$orderId',
      fetcher: () => repo.downloadInvoice(
        orderId: orderId,
        isSellerInvoice: txn.isSellerInvoice,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final transaction = widget.transaction;
    final colors = context.colors;
    final isCredit = transaction.type == TransactionType.credit;
    final statusColor = isCredit ? AppColors.success : colors.primary;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(transaction.icon, color: statusColor, size: 28),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              transaction.amount,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isCredit ? AppColors.success : colors.onSurface,
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  transaction.status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              transaction.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 20),
            TransactionDetailsCard(
              transaction: transaction,
              statusColor: statusColor,
            ),
            const SizedBox(height: 20),
            if (transaction.canDownloadInvoice) ...[
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _isDownloading ? null : _downloadInvoice,
                icon: _isDownloading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.download_rounded, size: 18),
                label: Text(
                  _isDownloading ? 'Downloading...' : 'Download Invoice',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 10),
            ],
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () => AppNavigator.pop(context),
              child: const Text(
                'Close',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
