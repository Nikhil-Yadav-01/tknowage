// lib/features/returns/presentation/return_book_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/components/empty_view.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import '../../auth/presentation/widgets/header_icon_button.dart';
import '../../book_scanner/domain/models/scan_mode.dart';
import '../../book_scanner/presentation/widgets/book_scanner_launcher.dart';
import 'providers/return_book_controller.dart';
import 'widgets/cafe_details_view.dart';
import 'widgets/community_reward_card.dart';
import 'widgets/return_action_bar.dart';
import 'widgets/return_book_loading_skeleton.dart';
import 'widgets/return_book_summary.dart';
import 'widgets/return_method_card.dart';

export 'providers/return_book_controller.dart';

class ReturnBookScreen extends ConsumerStatefulWidget {
  final String bookTitle;
  final String rentalId;

  const ReturnBookScreen({
    super.key,
    required this.bookTitle,
    this.rentalId = '',
  });

  @override
  ConsumerState<ReturnBookScreen> createState() => _ReturnBookScreenState();
}

class _ReturnBookScreenState extends ConsumerState<ReturnBookScreen> {
  bool _isSubmitting = false;

  ReturnBookQuery get _query => ReturnBookQuery(
        rentalId: widget.rentalId,
        bookTitle: widget.bookTitle,
      );

  Future<void> _confirmReturn() async {
    if (_isSubmitting) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final controller =
          ref.read(returnBookControllerProvider(_query).notifier);
      await controller.confirmReturn();

      if (!mounted) return;

      final current =
          ref.read(returnBookControllerProvider(_query)).valueOrNull;
      final method = current?.selectedMethod ?? ReturnMethod.cafeDrop;

      context.showSuccessSnackBar('Return confirmed using ${method.label}');
    } catch (error) {
      if (!mounted) return;
      final message = error is AppFailure
          ? error.message
          : 'Failed to confirm book return. Please try again.';
      context.showErrorSnackBar(message);
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _handleBack() {
    AppNavigator.maybePop(context);
  }

  Future<void> _openReturnScanner(ReturnBookOrder order) async {
    final orderId =
        order.rentalId.isNotEmpty ? order.rentalId : widget.rentalId;
    final confirmed = await BookScannerLauncher.open(
      context,
      ref,
      mode: BookScanMode.returnBook,
      expectedOrderId: orderId.isNotEmpty ? orderId : null,
      bookTitleHint: order.bookTitle,
    );
    if (!mounted || confirmed == null) return;
    await ref.read(returnBookControllerProvider(_query).notifier).refresh();
    if (!mounted) return;
    context.showSuccessSnackBar('Book return verified via QR scan.');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final asyncOrder = ref.watch(returnBookControllerProvider(_query));

    return FullPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'Return Book',
      leading: HeaderIconButton(
        icon: Icons.arrow_back_rounded,
        onPressed: _handleBack,
      ),
      maxWidth: 700,
      hasOwnScroll: true,
      bottomActionBar: ReturnActionBar(
        isSubmitting: _isSubmitting,
        onConfirm: _confirmReturn,
      ),
      body: AsyncStateView<ReturnBookOrder>(
        value: asyncOrder,
        emptyChecker: (order) => order.isEmpty,
        empty: const EmptyView(
          title: 'Return Not Available',
          message: 'Unable to locate an active rental eligible for return.',
        ),
        loading: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: const ReturnBookLoadingSkeleton(),
            ),
          ),
        ),
        onRetry: () =>
            ref.read(returnBookControllerProvider(_query).notifier).refresh(),
        builder: (order) {
          final selectedMethod = order.selectedMethod;

          return RefreshIndicator(
            onRefresh: () =>
                ref.read(returnBookControllerProvider(_query).notifier).refresh(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ReturnBookSummary(
                        bookImageUrl: order.bookImageUrl,
                        bookTitle: order.bookTitle,
                        author: order.author,
                        dueText: order.dueText,
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.qr_code_scanner_rounded),
                          label: const Text(
                            'Scan Book QR for Return',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          onPressed: () => _openReturnScanner(order),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Choose Return Method',
                        style: TextStyle(
                          color: colors.onSurface,
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ReturnMethodCard(
                        selected: selectedMethod == ReturnMethod.cafeDrop,
                        icon: Icons.local_cafe_outlined,
                        iconColor: colors.primary,
                        iconBackground: colors.primary.withAlpha(35),
                        title: 'Drop at Café',
                        subtitle:
                            'Nearest Partner: ${order.partnerCafeName}',
                        onTap: () {
                          ref
                              .read(returnBookControllerProvider(_query).notifier)
                              .selectMethod(ReturnMethod.cafeDrop);
                        },
                        child: CafeDetailsView(
                          isVisible: selectedMethod == ReturnMethod.cafeDrop,
                          cafeAddress: order.partnerCafeAddress,
                          cafeTiming: order.partnerCafeTiming,
                          distanceText: order.partnerCafeDistanceText,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ReturnMethodCard(
                        selected: order.isHomePickupAllowed &&
                            selectedMethod == ReturnMethod.homePickup,
                        isLocked: !order.isHomePickupAllowed,
                        icon: Icons.local_shipping_outlined,
                        iconColor: order.isHomePickupAllowed
                            ? colors.secondary
                            : colors.outline,
                        iconBackground: (order.isHomePickupAllowed
                                ? colors.secondary
                                : colors.outline)
                            .withAlpha(35),
                        title: 'Home Pickup',
                        subtitle: order.isHomePickupAllowed
                            ? 'Scheduled courier collection${order.activeMembershipPlan != null ? ' (Included with ${order.activeMembershipPlan})' : ''}'
                            : 'Active paid membership required to unlock',
                        badgeText: order.isHomePickupAllowed
                            ? (order.activeMembershipPlan?.toUpperCase() ??
                                'MEMBER')
                            : 'MEMBERSHIP',
                        onTap: () {
                          final selected = ref
                              .read(returnBookControllerProvider(_query).notifier)
                              .selectMethod(ReturnMethod.homePickup);
                          if (!selected) {
                            context.showSnackBar(
                              'Home Pickup is available only with an active paid membership.',
                              title: 'Membership Required',
                              actionLabel: 'View Plans',
                              onAction: () =>
                                  AppNavigator.toMembershipPlans(context),
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 28),
                      const CommunityRewardCard(),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
