// lib/features/returns/presentation/return_book_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_network_images.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import '../../auth/presentation/widgets/header_icon_button.dart';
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
  final String author;
  final String dueText;
  final String bookImageUrl;
  final String rentalId;

  const ReturnBookScreen({
    super.key,
    this.bookTitle = 'The Midnight Library',
    this.author = 'Matt Haig',
    this.dueText = 'Due in 2 days',
    this.bookImageUrl = AppNetworkImages.bookMidnightLibrary,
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
    } catch (_) {
      if (!mounted) return;
      context.showErrorSnackBar('Failed to confirm book return. Please try again.');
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
                        bookImageUrl: order.bookImageUrl.isNotEmpty
                            ? order.bookImageUrl
                            : widget.bookImageUrl,
                        bookTitle: order.bookTitle.isNotEmpty
                            ? order.bookTitle
                            : widget.bookTitle,
                        author: order.author.isNotEmpty
                            ? order.author
                            : widget.author,
                        dueText: order.dueText.isNotEmpty
                            ? order.dueText
                            : widget.dueText,
                      ),
                      const SizedBox(height: 30),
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
                        ),
                      ),
                      const SizedBox(height: 14),
                      ReturnMethodCard(
                        selected: selectedMethod == ReturnMethod.homePickup,
                        icon: Icons.local_shipping_outlined,
                        iconColor: colors.secondary,
                        iconBackground: colors.secondary.withAlpha(35),
                        title: 'Home Pickup',
                        subtitle: 'Scheduled courier collection',
                        badgeText: 'PREMIUM',
                        onTap: () {
                          ref
                              .read(returnBookControllerProvider(_query).notifier)
                              .selectMethod(ReturnMethod.homePickup);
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
