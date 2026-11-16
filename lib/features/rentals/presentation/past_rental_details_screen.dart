// lib/RentalDetailsScreen/screens/rental_details_screen.dart

import 'package:flutter/material.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import 'widgets/past_rental_book_hero.dart';
import 'widgets/past_rental_bottom_actions.dart';
import 'widgets/past_rental_cafe_details.dart';
import 'widgets/past_rental_payment_summary.dart';
import 'widgets/past_rental_review_dialog.dart';
import 'widgets/past_rental_timeline_card.dart';
import 'widgets/rental_timeline_models.dart';

class PastRentalDetailsScreen extends StatefulWidget {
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
  });

  @override
  State<PastRentalDetailsScreen> createState() =>
      _PastRentalDetailsScreenState();
}

class _PastRentalDetailsScreenState extends State<PastRentalDetailsScreen> {
  bool _isRentingAgain = false;

  final List<RentalTimelineItem> _timelineItems = const [
    RentalTimelineItem(
      title: 'Order Placed',
      subtitle: 'Sep 28, 2023 \u2022 10:45 AM',
      completed: true,
    ),
    RentalTimelineItem(
      title: 'Picked up from Blue Tokai Caf\u00E9',
      subtitle: 'Sep 30, 2023 \u2022 04:12 PM',
      completed: true,
    ),
    RentalTimelineItem(
      title: 'Returned on Oct 12, 2023',
      subtitle: 'Verified at Blue Tokai Caf\u00E9 \u2022 11:30 AM',
      completed: true,
      finalStep: true,
    ),
  ];

  void _handleBack() {
    AppNavigator.maybePop(context);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  void _openReviewDialog() {
    showPastRentalReviewDialog(
      context,
      bookTitle: widget.bookTitle,
      onSubmit: (rating, review) {
        _showMessage('Thank you for your review');
      },
    );
  }

  Future<void> _rentAgain() async {
    if (_isRentingAgain) return;

    setState(() {
      _isRentingAgain = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;

    setState(() {
      _isRentingAgain = false;
    });

    _showMessage('${widget.bookTitle} selected for rent again');
  }

  @override
  Widget build(BuildContext context) {
    return FullPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'Rental Details',
      onBack: _handleBack,
      maxWidth: 700,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      bottomActionBar: PastRentalBottomActions(
        onReview: _openReviewDialog,
        onRentAgain: _rentAgain,
        isRentingAgain: _isRentingAgain,
      ),
      body: Column(
        children: [
          PastRentalBookHero(
            imageUrl: widget.imageUrl,
            title: widget.bookTitle,
            author: widget.author,
            returnedDate: widget.returnedDate,
          ),
          const SizedBox(height: 16),
          PastRentalTimelineCard(items: _timelineItems),
          const SizedBox(height: 16),
          PastRentalPaymentSummary(
            rentalFee: widget.rentalFee,
            securityDeposit: widget.securityDeposit,
            refundedDeposit: widget.refundedDeposit,
            totalPaid: widget.totalPaid,
          ),
          const SizedBox(height: 16),
          PastRentalCafeDetails(
            cafeName: widget.cafeName,
            cafeAddress: widget.cafeAddress,
            cafeCity: widget.cafeCity,
            onOpenMap: () {
              _showMessage('Opening caf\u00E9 location');
            },
          ),
        ],
      ),
    );
  }
}
