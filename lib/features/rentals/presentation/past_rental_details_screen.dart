// lib/RentalDetailsScreen/screens/rental_details_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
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
  final String author;
  final String imageUrl;
  final String returnedDate;
  final String rentalFee;
  final String securityDeposit;
  final String refundedDeposit;
  final String totalPaid;
  final String cafeName;
  final String cafeAddress;
  final String cafeCity;
  final String rentalId;

  const PastRentalDetailsScreen({
    super.key,
    this.bookTitle = 'The Psychology of Money',
    this.author = 'Morgan Housel',
    this.imageUrl =
        'https://lh3.googleusercontent.com/aida-public/AB6AXuDcNaOOtEtL4OapvxcsmLACQHqKYf9N20J4v3spYYSdKcIv-dhnlIwHGAbfgkaMCZwaM-FPJi_84pKJa-GQdY1Q80Wz3qX0SVbn3WLI3HwR-JDFS_19CKGutH5QpKogmu5bprs5tZLjUXHVhdIwNgYEGYlA15ziUJDtRyzzzk2Kr9PXp5yFZhNevXdK6nM8V1Oh4aHBffBKUAcMAUYNBhkqjbBX46C1MWQhFkxmYi2WA2FSJleMyT32nA',
    this.returnedDate = 'Returned Oct 12, 2023',
    this.rentalFee = '\u20B9249',
    this.securityDeposit = '\u20B9500',
    this.refundedDeposit = '-\u20B9500',
    this.totalPaid = '\u20B9249',
    this.cafeName = 'Blue Tokai Coffee Roasters',
    this.cafeAddress = 'Galleria Market, DLF Phase 4',
    this.cafeCity = 'Gurugram, Haryana 122002',
    this.rentalId = '',
  });

  @override
  ConsumerState<PastRentalDetailsScreen> createState() =>
      _PastRentalDetailsScreenState();
}

class _PastRentalDetailsScreenState
    extends ConsumerState<PastRentalDetailsScreen> {
  bool _isRentingAgain = false;

  PastRentalQuery get _query => PastRentalQuery(
        rentalId: widget.rentalId,
        bookTitle: widget.bookTitle,
      );

  void _handleBack() {
    AppNavigator.maybePop(context);
  }

  void _openReviewDialog() {
    showPastRentalReviewDialog(
      context,
      bookTitle: widget.bookTitle,
      onSubmit: (rating, review) async {
        await ref
            .read(pastRentalControllerProvider(_query).notifier)
            .submitReview(rating, review);
        if (!mounted) return;
        context.showSuccessSnackBar('Thank you for your review');
      },
    );
  }

  Future<void> _rentAgain() async {
    if (_isRentingAgain) return;

    setState(() {
      _isRentingAgain = true;
    });

    try {
      await ref
          .read(pastRentalControllerProvider(_query).notifier)
          .rentAgain();
      if (!mounted) return;
      context.showSuccessSnackBar('${widget.bookTitle} selected for rent again');
    } catch (_) {
      if (!mounted) return;
      context.showErrorSnackBar('Failed to process rent again request');
    } finally {
      if (mounted) {
        setState(() {
          _isRentingAgain = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
                      imageUrl: details.imageUrl.isNotEmpty
                          ? details.imageUrl
                          : widget.imageUrl,
                      title: details.bookTitle.isNotEmpty
                          ? details.bookTitle
                          : widget.bookTitle,
                      author: details.author.isNotEmpty
                          ? details.author
                          : widget.author,
                      returnedDate: details.returnedDate.isNotEmpty
                          ? details.returnedDate
                          : widget.returnedDate,
                    ),
                    const SizedBox(height: 16),
                    PastRentalTimelineCard(items: details.timeline),
                    const SizedBox(height: 16),
                    PastRentalPaymentSummary(
                      rentalFee: details.rentalFee.isNotEmpty
                          ? details.rentalFee
                          : widget.rentalFee,
                      securityDeposit: details.securityDeposit.isNotEmpty
                          ? details.securityDeposit
                          : widget.securityDeposit,
                      refundedDeposit: details.refundedDeposit.isNotEmpty
                          ? details.refundedDeposit
                          : widget.refundedDeposit,
                      totalPaid: details.totalPaid.isNotEmpty
                          ? details.totalPaid
                          : widget.totalPaid,
                    ),
                    const SizedBox(height: 16),
                    PastRentalCafeDetails(
                      cafeName: details.cafeName.isNotEmpty
                          ? details.cafeName
                          : widget.cafeName,
                      cafeAddress: details.cafeAddress.isNotEmpty
                          ? details.cafeAddress
                          : widget.cafeAddress,
                      cafeCity: details.cafeCity.isNotEmpty
                          ? details.cafeCity
                          : widget.cafeCity,
                      onOpenMap: () {
                        context.showInfoSnackBar('Opening caf\u00E9 location');
                      },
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
