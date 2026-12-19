// lib/RentalDetailsScreen/screens/rental_details_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/location/map_launcher.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../core/utils/invoice_downloader.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/components/empty_view.dart';
import '../../../shared/presentation/components/verification_required_dialog.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import '../../auth/domain/policies/verification_policy.dart';
import '../../auth/presentation/providers/auth_session_provider.dart';
import '../data/repositories/rentals_repository_provider.dart';
import 'providers/past_rental_controller.dart';
import 'widgets/past_rental_book_hero.dart';
import 'widgets/past_rental_bottom_actions.dart';
import 'widgets/past_rental_cafe_details.dart';
import 'widgets/past_rental_loading_skeleton.dart';
import 'widgets/past_rental_payment_summary.dart';
import 'widgets/past_rental_review_dialog.dart';
import 'widgets/past_rental_timeline_card.dart';

export 'providers/past_rental_controller.dart';

class PastRentalDetailsScreen extends ConsumerStatefulWidget {
  final String bookTitle;
  final String rentalId;

  const PastRentalDetailsScreen({
    super.key,
    required this.bookTitle,
    this.rentalId = '',
  });

  @override
  ConsumerState<PastRentalDetailsScreen> createState() =>
      _PastRentalDetailsScreenState();
}

class _PastRentalDetailsScreenState
    extends ConsumerState<PastRentalDetailsScreen> {
  bool _isRentingAgain = false;
  bool _isDownloadingInvoice = false;
  bool _redirectedGuest = false;

  Future<void> _downloadInvoice(PastRentalDetails details) async {
    if (_isDownloadingInvoice || !details.canDownloadInvoice) return;
    final repo = ref.read(rentalsRepositoryProvider);
    final label = (details.returnNo?.trim().isNotEmpty ?? false)
        ? 'return_${details.returnNo!.trim()}'
        : 'invoice_${details.rentalId.isNotEmpty ? details.rentalId : details.orderId}';

    setState(() => _isDownloadingInvoice = true);
    try {
      await InvoiceDownloader.runInvoiceDownload(
        context,
        fallbackFileName: label,
        fetcher: () => repo.downloadRentalInvoice(
          orderId: details.orderId,
          returnNo: details.returnNo,
        ),
      );
    } finally {
      if (mounted) setState(() => _isDownloadingInvoice = false);
    }
  }

  PastRentalQuery get _query => PastRentalQuery(
        rentalId: widget.rentalId,
        bookTitle: widget.bookTitle,
      );

  void _handleBack() {
    AppNavigator.maybePop(context);
  }

  void _openReviewDialog() {
    final title = ref
            .read(pastRentalControllerProvider(_query))
            .valueOrNull
            ?.bookTitle ??
        widget.bookTitle;
    showPastRentalReviewDialog(
      context,
      bookTitle: title,
      onSubmit: (rating, review) async {
        try {
          await ref
              .read(pastRentalControllerProvider(_query).notifier)
              .submitReview(rating, review);
          if (!mounted) return;
          context.showSuccessSnackBar('Thank you for your review');
        } catch (e) {
          if (!mounted) return;
          context.showErrorSnackBar(AppFailure.from(e).message);
        }
      },
    );
  }

  Future<void> _rentAgain() async {
    if (_isRentingAgain) return;

    final authUser = ref.read(authSessionProvider).user;
    if (!VerificationPolicy.canRentAgain(authUser)) {
      await showVerificationRequiredDialog(
        context,
        user: authUser,
        actionLabel: 'rent books again',
      );
      return;
    }

    setState(() {
      _isRentingAgain = true;
    });

    try {
      await ref
          .read(pastRentalControllerProvider(_query).notifier)
          .rentAgain();
      if (!mounted) return;
      final details =
          ref.read(pastRentalControllerProvider(_query)).valueOrNull;
      final title = details?.bookTitle ?? widget.bookTitle;
      final price = double.tryParse(
            (details?.rentalFee ?? '').replaceAll(RegExp(r'[^\d.]'), ''),
          ) ??
          0.0;
      context.showSuccessSnackBar(
        title.isNotEmpty
            ? '$title selected for rent again'
            : 'Selected for rent again',
        actionLabel: 'View Cart',
        onAction: () => AppNavigator.toBookCart(
          context,
          bookTitle: title,
          price: price,
          isRental: true,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      context.showErrorSnackBar(AppFailure.from(e).message);
    } finally {
      if (mounted) {
        setState(() {
          _isRentingAgain = false;
        });
      }
    }
  }

  Future<void> _openCafeDirections(PastRentalDetails details) async {
    final status = await ref.read(mapLauncherProvider).openDirections(
          latitude: details.cafeLatitude,
          longitude: details.cafeLongitude,
          label: details.cafeName,
        );
    if (!mounted) return;
    if (status == MapLaunchStatus.invalidCoordinates) {
      context.showInfoSnackBar('Location coordinates unavailable for this order');
    } else if (status == MapLaunchStatus.unsupportedDevice) {
      context.showErrorSnackBar('Could not open maps on this device');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isGuest = ref.watch(
      authSessionProvider.select((session) => session.isGuestSession),
    );
    if (isGuest && !_redirectedGuest) {
      _redirectedGuest = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) AppNavigator.toLogin(context);
      });
    }

    final asyncDetails = ref.watch(pastRentalControllerProvider(_query));

    return FullPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'Rental Details',
      onBack: _handleBack,
      maxWidth: 700,
      hasOwnScroll: true,
      bottomActionBar: PastRentalBottomActions(
        onReview: _openReviewDialog,
        onRentAgain: _rentAgain,
        isRentingAgain: _isRentingAgain,
      ),
      body: AsyncStateView<PastRentalDetails>(
        value: asyncDetails,
        emptyChecker: (details) => details.bookTitle.isEmpty,
        empty: const EmptyView(
          title: 'Rental Details Not Found',
          message: 'Unable to locate details for this past rental.',
        ),
        loading: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: const PastRentalLoadingSkeleton(),
            ),
          ),
        ),
        onRetry: () =>
            ref.read(pastRentalControllerProvider(_query).notifier).refresh(),
        builder: (details) => RefreshIndicator(
          onRefresh: () =>
              ref.read(pastRentalControllerProvider(_query).notifier).refresh(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PastRentalBookHero(
                      imageUrl: details.imageUrl,
                      title: details.bookTitle,
                      author: details.author,
                      returnedDate: details.returnedDate,
                    ),
                    const SizedBox(height: 16),
                    PastRentalTimelineCard(items: details.timeline),
                    const SizedBox(height: 16),
                    PastRentalPaymentSummary(
                      rentalFee: details.rentalFee,
                      securityDeposit: details.securityDeposit,
                      refundedDeposit: details.refundedDeposit,
                      totalPaid: details.totalPaid,
                    ),
                    if (details.canDownloadInvoice) ...[
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _isDownloadingInvoice
                            ? null
                            : () => _downloadInvoice(details),
                        icon: _isDownloadingInvoice
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.download_rounded, size: 18),
                        label: Text(
                          _isDownloadingInvoice
                              ? 'Downloading...'
                              : 'Download Invoice',
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    PastRentalCafeDetails(
                      cafeName: details.cafeName,
                      cafeAddress: details.cafeAddress,
                      cafeCity: details.cafeCity,
                      onOpenMap: () => _openCafeDirections(details),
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
