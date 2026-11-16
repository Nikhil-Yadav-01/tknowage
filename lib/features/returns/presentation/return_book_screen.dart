// lib/features/returns/presentation/return_book_screen.dart

import 'package:flutter/material.dart';
import '../../../core/constants/app_network_images.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import '../../auth/presentation/widgets/header_icon_button.dart';
import 'widgets/cafe_details_view.dart';
import 'widgets/community_reward_card.dart';
import 'widgets/return_action_bar.dart';
import 'widgets/return_book_summary.dart';
import 'widgets/return_method_card.dart';

enum ReturnMethod { cafeDrop, homePickup }

class ReturnBookScreen extends StatefulWidget {
  final String bookTitle;
  final String author;
  final String dueText;
  final String bookImageUrl;

  const ReturnBookScreen({
    super.key,
    this.bookTitle = 'The Midnight Library',
    this.author = 'Matt Haig',
    this.dueText = 'Due in 2 days',
    this.bookImageUrl = AppNetworkImages.bookMidnightLibrary,
  });

  @override
  State<ReturnBookScreen> createState() => _ReturnBookScreenState();
}

class _ReturnBookScreenState extends State<ReturnBookScreen> {
  ReturnMethod _selectedMethod = ReturnMethod.cafeDrop;
  bool _isSubmitting = false;

  Future<void> _confirmReturn() async {
    if (_isSubmitting) return;

    setState(() {
      _isSubmitting = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 900));

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
    });

    final String method = _selectedMethod == ReturnMethod.cafeDrop
        ? 'Drop at Café'
        : 'Home Pickup';

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Return confirmed using $method'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _handleBack() {
    AppNavigator.maybePop(context);
  }

  @override
  Widget build(BuildContext context) {
    return FullPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'Return Book',
      leading: HeaderIconButton(
        icon: Icons.arrow_back_rounded,
        onPressed: _handleBack,
      ),
      maxWidth: 700,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      bottomActionBar: ReturnActionBar(
        isSubmitting: _isSubmitting,
        onConfirm: _confirmReturn,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ReturnBookSummary(
            bookImageUrl: widget.bookImageUrl,
            bookTitle: widget.bookTitle,
            author: widget.author,
            dueText: widget.dueText,
          ),
          const SizedBox(height: 30),
          _buildReturnMethods(),
          const SizedBox(height: 28),
          const CommunityRewardCard(),
        ],
      ),
    );
  }

  Widget _buildReturnMethods() {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
          selected: _selectedMethod == ReturnMethod.cafeDrop,
          icon: Icons.local_cafe_outlined,
          iconColor: colors.primary,
          iconBackground: colors.primary.withAlpha(35),
          title: 'Drop at Café',
          subtitle: 'Nearest Partner: Blue Bottle, Soho',
          onTap: () {
            setState(() {
              _selectedMethod = ReturnMethod.cafeDrop;
            });
          },
          child: CafeDetailsView(
            isVisible: _selectedMethod == ReturnMethod.cafeDrop,
          ),
        ),
        const SizedBox(height: 14),
        ReturnMethodCard(
          selected: _selectedMethod == ReturnMethod.homePickup,
          icon: Icons.local_shipping_outlined,
          iconColor: colors.secondary,
          iconBackground: colors.secondary.withAlpha(35),
          title: 'Home Pickup',
          subtitle: 'Scheduled courier collection',
          badgeText: 'PREMIUM',
          onTap: () {
            setState(() {
              _selectedMethod = ReturnMethod.homePickup;
            });
          },
        ),
      ],
    );
  }
}
