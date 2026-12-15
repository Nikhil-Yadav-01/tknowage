import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/components/empty_view.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import '../../auth/presentation/providers/auth_session_provider.dart';
import '../../book_scanner/domain/models/scan_mode.dart';
import '../../book_scanner/presentation/widgets/book_scanner_launcher.dart';
import 'providers/active_rental_controller.dart';
import 'widgets/active_rental_book_header.dart';
import 'widgets/active_rental_destination_card.dart';
import 'widgets/active_rental_loading_skeleton.dart';
import 'widgets/active_rental_logistics_card.dart';
import 'widgets/active_rental_payment_card.dart';
import 'widgets/active_rental_status_card.dart';

export 'providers/active_rental_controller.dart';

class ActiveRentalDetailsScreen extends ConsumerWidget {
  final String rentalId;

  const ActiveRentalDetailsScreen({
    super.key,
    required this.rentalId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isGuest = ref.watch(
      authSessionProvider.select((session) => session.isGuestSession),
    );
    if (isGuest) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) AppNavigator.toLogin(context);
      });
    }

    final colors = context.colors;
    final asyncDetails = ref.watch(activeRentalControllerProvider(rentalId));

    return FullPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'Rental Details',
      hasOwnScroll: true,
      actions: [
        IconButton(
          tooltip: 'Copy rental details',
          icon: Icon(Icons.share_outlined, color: colors.onSurfaceVariant),
          onPressed: () async {
            final details = asyncDetails.valueOrNull;
            if (details == null) {
              context.showInfoSnackBar('Rental details not loaded yet');
              return;
            }

            await Clipboard.setData(
              ClipboardData(
                text: '${details.bookTitle} by ${details.author}\n'
                    'Return: ${details.cafeName}\n'
                    'Total Paid: ${details.totalPaid}',
              ),
            );

            if (!context.mounted) return;

            context.showSuccessSnackBar('Rental details copied');
          },
        ),
        const SizedBox(width: 8),
      ],
      body: AsyncStateView<ActiveRentalDetails>(
        value: asyncDetails,
        emptyChecker: (details) =>
            details.rentalId.isEmpty && details.bookTitle.isEmpty,
        empty: const EmptyView(
          title: 'Rental Not Found',
          message: 'Unable to locate details for this rental order.',
        ),
        loading: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 850),
              child: const ActiveRentalLoadingSkeleton(),
            ),
          ),
        ),
        onRetry: () =>
            ref.read(activeRentalControllerProvider(rentalId).notifier).refresh(),
        builder: (details) => RefreshIndicator(
          onRefresh: () =>
              ref.read(activeRentalControllerProvider(rentalId).notifier).refresh(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 850),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ActiveRentalBookHeader(
                      bookImage: details.bookImage,
                      title: details.bookTitle,
                      author: details.author,
                      categories: details.categories,
                    ),
                    const SizedBox(height: 28),
                    ActiveRentalStatusCard(
                      statusText: details.statusText,
                      dueInText: details.dueInText,
                      progress: details.progress,
                      progressPercentage: details.progressPercentage,
                      startDate: details.startDate,
                      dueDate: details.dueDate,
                    ),
                    if (!details.statusText.toLowerCase().contains('return')) ...[
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 50,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.qr_code_scanner_rounded),
                          label: const Text(
                            'Scan Book QR to Confirm Receipt',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          onPressed: () async {
                            final confirmed = await BookScannerLauncher.open(
                              context,
                              ref,
                              mode: BookScanMode.receive,
                              expectedOrderId: details.rentalId,
                              bookTitleHint: details.bookTitle,
                            );
                            if (confirmed != null && context.mounted) {
                              ref
                                  .read(activeRentalControllerProvider(rentalId)
                                      .notifier)
                                  .refresh();
                              context.showSuccessSnackBar(
                                'Book receipt verified via QR scan.',
                              );
                            }
                          },
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    ActiveRentalDestinationCard(
                      cafeName: details.cafeName,
                      address: details.cafeAddress,
                    ),
                    const SizedBox(height: 24),
                    ActiveRentalLogisticsCard(
                      cafeImage: details.cafeImage,
                      collectionPointName: details.collectionPointName,
                      pickupDate: details.pickupDate,
                      returnDueDate: details.returnDueDate,
                      verifiedUserName: details.verifiedUserName,
                    ),
                    const SizedBox(height: 24),
                    ActiveRentalPaymentCard(
                      rentalFee: details.rentalFee,
                      securityDeposit: details.securityDeposit,
                      serviceCharge: details.serviceCharge,
                      totalPaid: details.totalPaid,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
