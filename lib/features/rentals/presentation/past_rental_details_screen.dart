// lib/RentalDetailsScreen/screens/rental_details_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/components/empty_view.dart';
import '../../../shared/presentation/components/verification_required_dialog.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import '../../auth/domain/policies/verification_policy.dart';
import '../../auth/presentation/providers/auth_session_provider.dart';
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
      final title = ref
              .read(pastRentalControllerProvider(_query))
              .valueOrNull
              ?.bookTitle ??
          widget.bookTitle;
      context.showSuccessSnackBar(
        title.isNotEmpty
            ? '$title selected for rent again'
            : 'Selected for rent again',
      );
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
                    const SizedBox(height: 16),
                    PastRentalCafeDetails(
                      cafeName: details.cafeName,
                      cafeAddress: details.cafeAddress,
                      cafeCity: details.cafeCity,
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
