// lib/RentalDetailsScreen/screens/rental_details_screen.dart

import 'dart:ui';

import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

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
      _RentalDetailsScreenState();
}

class _RentalDetailsScreenState
    extends State<PastRentalDetailsScreen> {
  static const Color _primary = AppColors.primary;
  static const Color _primaryContainer = AppColors.primaryLight;
  static const Color _background = AppColors.backgroundLight;
  static const Color _surfaceContainer = AppColors.surfaceContainer;
  static const Color _surfaceContainerHigh = AppColors.surfaceContainerHigh;
  static const Color _outline = AppColors.outline;
  static const Color _outlineVariant = AppColors.outlineVariant;
  static const Color _onSurface = AppColors.onSurface;
  static const Color _onSurfaceVariant = AppColors.onSurfaceVariant;
  static const Color _success = AppColors.success;

  bool _isRentingAgain = false;

  final List<_RentalTimelineItem> _timelineItems = const [
    _RentalTimelineItem(
      title: 'Order Placed',
      subtitle: 'Sep 28, 2023 \u2022 10:45 AM',
      completed: true,
    ),
    _RentalTimelineItem(
      title: 'Picked up from Blue Tokai Caf\u00E9',
      subtitle: 'Sep 30, 2023 \u2022 04:12 PM',
      completed: true,
    ),
    _RentalTimelineItem(
      title: 'Returned on Oct 12, 2023',
      subtitle: 'Verified at Blue Tokai Caf\u00E9 \u2022 11:30 AM',
      completed: true,
      finalStep: true,
    ),
  ];

  void _handleBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _openReviewDialog() {
    int selectedRating = 0;
    final TextEditingController reviewController =
    TextEditingController();

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              title: const Text(
                'Rate & Review',
                style: TextStyle(
                  color: _onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.bookTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: _onSurfaceVariant,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List<Widget>.generate(
                        5,
                            (index) {
                          final int rating = index + 1;

                          return IconButton(
                            onPressed: () {
                              setDialogState(() {
                                selectedRating = rating;
                              });
                            },
                            icon: Icon(
                              rating <= selectedRating
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              color: const Color(0xFFFFB400),
                              size: 32,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: reviewController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: 'Write your review...',
                        filled: true,
                        fillColor: _surfaceContainer,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: selectedRating == 0
                      ? null
                      : () {
                    Navigator.of(dialogContext).pop();

                    _showMessage(
                      'Thank you for your review',
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Submit'),
                ),
              ],
            );
          },
        );
      },
    ).whenComplete(reviewController.dispose);
  }

  Future<void> _rentAgain() async {
    if (_isRentingAgain) return;

    setState(() {
      _isRentingAgain = true;
    });

    await Future<void>.delayed(
      const Duration(milliseconds: 800),
    );

    if (!mounted) return;

    setState(() {
      _isRentingAgain = false;
    });

    _showMessage(
      '${widget.bookTitle} selected for rent again',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  16,
                  20,
                  32,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 700,
                    ),
                    child: Column(
                      children: [
                        _buildBookHero(),
                        const SizedBox(height: 16),
                        _buildTimelineCard(),
                        const SizedBox(height: 16),
                        _buildPaymentSummary(),
                        const SizedBox(height: 16),
                        _buildCafeDetails(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomActions(),
    );
  }

  Widget _buildTopBar() {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 14,
          sigmaY: 14,
        ),
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: _background.withValues(alpha: 0.82),
            border: const Border(
              bottom: BorderSide(
                color: Color(0x33BDC8D1),
              ),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 12,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: _handleBack,
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: _primary,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 52),
                child: Text(
                  'Rental Details',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _primary,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBookHero() {
    return _DetailsCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _NetworkImage(
            imageUrl: widget.imageUrl,
            width: 118,
            height: 174,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: SizedBox(
              height: 174,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          color: Color(0xFF15803D),
                          size: 15,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Returned',
                          style: TextStyle(
                            color: Color(0xFF15803D),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.bookTitle,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _onSurface,
                      fontSize: 21,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    widget.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _outline,
                      fontSize: 14,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        color: _primary,
                        size: 18,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          widget.returnedDate,
                          style: const TextStyle(
                            color: _primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineCard() {
    return _DetailsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle(title: 'Timeline'),
          const SizedBox(height: 20),
          ...List<Widget>.generate(
            _timelineItems.length,
                (index) {
              final _RentalTimelineItem item =
              _timelineItems[index];

              return _TimelineTile(
                item: item,
                showLine: index != _timelineItems.length - 1,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentSummary() {
    return _DetailsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle(
            title: 'Payment Summary',
          ),
          const SizedBox(height: 18),
          _PaymentRow(
            title: 'Rental Fee (14 Days)',
            value: widget.rentalFee,
          ),
          const SizedBox(height: 13),
          _PaymentRow(
            title: 'Security Deposit',
            value: widget.securityDeposit,
          ),
          const SizedBox(height: 13),
          _PaymentRow(
            title: 'Refunded Deposit',
            value: widget.refundedDeposit,
            success: true,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(
              height: 1,
              color: Color(0x66BDC8D1),
            ),
          ),
          _PaymentRow(
            title: 'Total Paid',
            value: widget.totalPaid,
            total: true,
          ),
        ],
      ),
    );
  }

  Widget _buildCafeDetails() {
    return _DetailsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    const _SectionTitle(
                      title: 'Partner Caf\u00E9',
                    ),
                    const SizedBox(height: 7),
                    Text(
                      widget.cafeName,
                      style: const TextStyle(
                        color: _onSurface,
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: _surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.local_cafe_rounded,
                  color: _primary,
                  size: 28,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: _outline,
                size: 21,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.cafeAddress,
                      style: const TextStyle(
                        color: _onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.cafeCity,
                      style: const TextStyle(
                        color: _outline,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _buildMapPreview(),
        ],
      ),
    );
  }

  Widget _buildMapPreview() {
    return InkWell(
      onTap: () {
        _showMessage('Opening caf\u00E9 location');
      },
      borderRadius: BorderRadius.circular(16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: double.infinity,
          height: 132,
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.network(
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuDwY30YuCW4fv7gXdZnXbXYQDDJkvOzSdq0quRqA8R7GMc5fRq65ql3u_XyemVychR9DBPpLQVpJymHnNBGofdNs3x37kzHSOlG1JNWfxQp2a7_Mv5sFczdxDR96oDKmEdegx9zfg89MysqO7-9hYwxCR53mQqDWxLZ82LbxRd9AotNKvV2w2r8ORomqdX0HLNGVjHL7wX2rIBOkr983Y9rNqSzQPHecWHQRFVfcNw8dD-ydrVW9KO18Q',
                  fit: BoxFit.cover,
                  errorBuilder: (
                      context,
                      error,
                      stackTrace,
                      ) {
                    return const ColoredBox(
                      color: _surfaceContainerHigh,
                      child: Center(
                        child: Icon(
                          Icons.map_outlined,
                          color: _primary,
                          size: 44,
                        ),
                      ),
                    );
                  },
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.18),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 12,
                bottom: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.directions_outlined,
                        color: _primary,
                        size: 17,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'Directions',
                        style: TextStyle(
                          color: _primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomActions() {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 16,
          sigmaY: 16,
        ),
        child: SafeArea(
          top: false,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(
              20,
              12,
              20,
              12,
            ),
            decoration: BoxDecoration(
              color: _background.withValues(alpha: 0.9),
              border: const Border(
                top: BorderSide(
                  color: Color(0x4DBDC8D1),
                ),
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x12000000),
                  blurRadius: 22,
                  offset: Offset(0, -8),
                ),
              ],
            ),
            child: Align(
              alignment: Alignment.center,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 700,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 54,
                        child: OutlinedButton(
                          onPressed: _openReviewDialog,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _primary,
                            side: const BorderSide(
                              color: _primary,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(14),
                            ),
                          ),
                          child: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Rate & Review',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 54,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                _primaryContainer,
                                _primary,
                              ],
                            ),
                            borderRadius:
                            BorderRadius.circular(14),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x3300658E),
                                blurRadius: 14,
                                offset: Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            borderRadius:
                            BorderRadius.circular(14),
                            child: InkWell(
                              onTap: _isRentingAgain
                                  ? null
                                  : _rentAgain,
                              borderRadius:
                              BorderRadius.circular(14),
                              child: Center(
                                child: _isRentingAgain
                                    ? const SizedBox(
                                  width: 21,
                                  height: 21,
                                  child:
                                  CircularProgressIndicator(
                                    strokeWidth: 2.3,
                                    color: Colors.white,
                                  ),
                                )
                                    : const Text(
                                  'Rent Again',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight:
                                    FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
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

class _DetailsCard extends StatelessWidget {
  final Widget child;

  const _DetailsCard({
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE0E8ED),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 20,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        color: _RentalDetailsScreenState._outline,
        fontSize: 11,
        letterSpacing: 1.1,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _TimelineTile extends StatelessWidget {
  final _RentalTimelineItem item;
  final bool showLine;

  const _TimelineTile({
    required this.item,
    required this.showLine,
  });

  @override
  Widget build(BuildContext context) {
    final Color indicatorColor = item.finalStep
        ? _RentalDetailsScreenState._success
        : _RentalDetailsScreenState._primary;

    final Color ringColor = item.finalStep
        ? const Color(0xFFDCFCE7)
        : const Color(0xFFC7E7FF);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 22,
            child: Column(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: indicatorColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: ringColor,
                      width: 4,
                    ),
                  ),
                ),
                if (showLine)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(
                        vertical: 4,
                      ),
                      color: _RentalDetailsScreenState
                          ._outlineVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: showLine ? 24 : 0,
              ),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: TextStyle(
                      color:
                      _RentalDetailsScreenState._onSurface,
                      fontSize: 14,
                      fontWeight: item.finalStep
                          ? FontWeight.w700
                          : FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.subtitle,
                    style: const TextStyle(
                      color:
                      _RentalDetailsScreenState._outline,
                      fontSize: 11,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  final String title;
  final String value;
  final bool success;
  final bool total;

  const _PaymentRow({
    required this.title,
    required this.value,
    this.success = false,
    this.total = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color textColor = success
        ? _RentalDetailsScreenState._success
        : total
        ? _RentalDetailsScreenState._onSurface
        : _RentalDetailsScreenState._onSurfaceVariant;

    final Color valueColor = success
        ? _RentalDetailsScreenState._success
        : total
        ? _RentalDetailsScreenState._primary
        : _RentalDetailsScreenState._onSurface;

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: textColor,
              fontSize: total ? 20 : 14,
              fontWeight: total
                  ? FontWeight.w700
                  : success
                  ? FontWeight.w600
                  : FontWeight.w400,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: total ? 22 : 14,
            fontWeight:
            total ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _NetworkImage extends StatelessWidget {
  final String imageUrl;
  final double width;
  final double height;

  const _NetworkImage({
    required this.imageUrl,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(11),
      child: SizedBox(
        width: width,
        height: height,
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          loadingBuilder: (
              context,
              child,
              loadingProgress,
              ) {
            if (loadingProgress == null) return child;

            return const ColoredBox(
              color:
              _RentalDetailsScreenState._surfaceContainer,
              child: Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: _RentalDetailsScreenState._primary,
                ),
              ),
            );
          },
          errorBuilder: (
              context,
              error,
              stackTrace,
              ) {
            return const ColoredBox(
              color:
              _RentalDetailsScreenState._surfaceContainer,
              child: Center(
                child: Icon(
                  Icons.menu_book_rounded,
                  color: _RentalDetailsScreenState._primary,
                  size: 38,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RentalTimelineItem {
  final String title;
  final String subtitle;
  final bool completed;
  final bool finalStep;

  const _RentalTimelineItem({
    required this.title,
    required this.subtitle,
    required this.completed,
    this.finalStep = false,
  });
}