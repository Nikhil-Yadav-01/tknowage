// lib/BookDetailsScreen/screens/book_details_screen.dart

import 'dart:ui';

import 'package:flutter/material.dart';
import '../../Book/book_cart_screen.dart';

class BookDetailsScreen extends StatefulWidget {
  const BookDetailsScreen({super.key, this.bookTitle = 'Atomic Habits', this.author = 'James Clear', this.buyPrice = 349, this.rentPrice = 15});
  final String bookTitle;
  final String author;
  final double buyPrice;
  final double rentPrice;

  @override
  State<BookDetailsScreen> createState() =>
      _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  static const Color _primary = Color(0xFF00658E);
  static const Color _primaryContainer = Color(0xFF35B6F6);
  static const Color _secondaryContainer = Color(0xFF5ABCFF);
  static const Color _background = Color(0xFFF6FAFF);
  static const Color _surfaceContainerLow =
  Color(0xFFF0F4F9);
  static const Color _surfaceContainerHigh =
  Color(0xFFE4E9EE);
  static const Color _outline = Color(0xFF6E7881);
  static const Color _outlineVariant = Color(0xFFBDC8D1);
  static const Color _onSurface = Color(0xFF171C20);
  static const Color _onSurfaceVariant = Color(0xFF3E4850);
  static const Color _starColor = Color(0xFFFFB400);

  bool _showFullSummary = false;
  bool _isAddingToCart = false;
  bool _isBuying = false;
  bool _isRenting = false;

  final List<_AvailabilityItem> _availabilityItems = const [
    _AvailabilityItem(
      name: 'Blue Tokai',
      distance: '0.8 km away',
      icon: Icons.local_cafe_outlined,
    ),
    _AvailabilityItem(
      name: 'Third Wave Coffee',
      distance: '1.2 km away',
      icon: Icons.coffee_outlined,
    ),
  ];

  Future<void> _handleAction({
    required _BookAction action,
  }) async {
    final bool loading;

    switch (action) {
      case _BookAction.cart:
        loading = _isAddingToCart;
      case _BookAction.buy:
        loading = _isBuying;
      case _BookAction.rent:
        loading = _isRenting;
    }

    if (loading) return;

    setState(() {
      switch (action) {
        case _BookAction.cart:
          _isAddingToCart = true;
        case _BookAction.buy:
          _isBuying = true;
        case _BookAction.rent:
          _isRenting = true;
      }
    });

    await Future<void>.delayed(
      const Duration(milliseconds: 900),
    );

    if (!mounted) return;

    setState(() {
      switch (action) {
        case _BookAction.cart:
          _isAddingToCart = false;
        case _BookAction.buy:
          _isBuying = false;
        case _BookAction.rent:
          _isRenting = false;
      }
    });

    final String message;

    switch (action) {
      case _BookAction.cart:
        message = 'Book added to cart';
      case _BookAction.buy:
        message = 'Book selected for purchase';
      case _BookAction.rent:
        message = 'Book selected for rent';
    }

    if (!mounted) return;
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => BookCartScreen(bookTitle: widget.bookTitle, price: action == _BookAction.rent ? widget.rentPrice : widget.buyPrice, isRental: action == _BookAction.rent)));
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
        ),
      );
  }

  void _handleBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  void _handleShare() {
    _showMessage('Share integration pending');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,

      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildTopAppBar(),

            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(
                  20,
                  16,
                  20,
                  32,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 1200,
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        _buildHeroSection(),
                        const SizedBox(height: 24),
                        _buildDetailsLayout(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: _buildBottomActionBar(),
    );
  }

  Widget _buildTopAppBar() {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 16,
          sigmaY: 16,
        ),
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.82),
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
          child: Row(
            children: [
              IconButton(
                onPressed: _handleBack,
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: _primary,
                ),
              ),
              const SizedBox(width: 4),
              const Expanded(
                child: Text(
                  'Book Details',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _primary,
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                onPressed: _handleShare,
                icon: const Icon(
                  Icons.share_outlined,
                  color: _primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth >= 760;

        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 48 : 24,
            vertical: 42,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.48),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.7),
            ),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -90,
                right: -80,
                child: _GlowCircle(
                  color: _primaryContainer.withValues(alpha: 0.18),
                ),
              ),
              Positioned(
                left: -80,
                bottom: -90,
                child: _GlowCircle(
                  color: _secondaryContainer.withValues(alpha: 0.16),
                ),
              ),
              if (isDesktop)
                Row(
                  children: [
                    Expanded(
                      child: _buildBookCover(
                        width: 310,
                        height: 465,
                      ),
                    ),
                    const SizedBox(width: 48),
                    const Expanded(
                      child: _BookInformation(
                        centered: false,
                      ),
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    _buildBookCover(
                      width: 230,
                      height: 345,
                    ),
                    const SizedBox(height: 32),
                    const _BookInformation(
                      centered: true,
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBookCover({
    required double width,
    required double height,
  }) {
    return Center(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 30,
              offset: Offset(12, 18),
            ),
            BoxShadow(
              color: Color(0x1F000000),
              blurRadius: 8,
              offset: Offset(-4, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: const _NetworkImage(
            imageUrl:
            'https://lh3.googleusercontent.com/aida/AP1WRLtiE9fJj3GEGM3PLx80rCFLuphgX0dDISm6TDEn6r9yIzGLkujqEs0mVpf9gBnAEjXqojsu0VOc-lK8VWQ3TOEHu84klgbBZ1D1l4Ls1n7_sgIu0qeg9wQmxXdmtfrCRpBMK1uAi26UMpuoW44xO6dRd4vkswhxjcRQ2GkgAICkzy_I7Spnb9hY844MNotTPN1_1xUgTAFBDUD9cumNZ9gfQ8t_LzmvG7NPrQTaywPJY4vChR-SPiCv3M3b',
          ),
        ),
      ),
    );
  }

  Widget _buildDetailsLayout() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth >= 850;

        if (!isDesktop) {
          return Column(
            children: [
              _buildAboutCard(),
              const SizedBox(height: 20),
              _buildReviewCard(),
              const SizedBox(height: 20),
              _buildAvailabilityCard(),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Column(
                children: [
                  _buildAboutCard(),
                  const SizedBox(height: 20),
                  _buildReviewCard(),
                ],
              ),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: _buildAvailabilityCard(),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAboutCard() {
    const String shortSummary =
        'No matter your goals, Atomic Habits offers a proven '
        'framework for improving—every day. James Clear, one '
        'of the world\'s leading experts on habit formation, '
        'reveals practical strategies that will teach you '
        'exactly how to form good habits, break bad ones, and '
        'master the tiny behaviors that lead to remarkable '
        'results.';

    const String extraSummary =
        ' Drawing on proven ideas from biology, psychology, '
        'and neuroscience, the book provides a practical guide '
        'for making good habits inevitable and bad habits '
        'impossible.';

    return _ContentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'About the Book',
            style: TextStyle(
              color: _onSurface,
              fontSize: 23,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _showFullSummary
                ? '$shortSummary$extraSummary'
                : shortSummary,
            style: const TextStyle(
              color: _onSurfaceVariant,
              fontSize: 17,
              height: 1.65,
            ),
          ),
          const SizedBox(height: 14),
          TextButton.icon(
            onPressed: () {
              setState(() {
                _showFullSummary = !_showFullSummary;
              });
            },
            iconAlignment: IconAlignment.end,
            icon: Icon(
              _showFullSummary
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.keyboard_arrow_down_rounded,
              size: 19,
            ),
            label: Text(
              _showFullSummary
                  ? 'Show less'
                  : 'Read full summary',
            ),
            style: TextButton.styleFrom(
              foregroundColor: _primary,
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard() {
    return _ContentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Reader Reviews',
                  style: TextStyle(
                    color: _onSurface,
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  _showMessage('Showing all reviews');
                },
                child: const Text('See all'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const _ReviewItem(),
        ],
      ),
    );
  }

  Widget _buildAvailabilityCard() {
    return _ContentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Available Nearby',
            style: TextStyle(
              color: _onSurface,
              fontSize: 23,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 22),
          ...List<Widget>.generate(
            _availabilityItems.length,
                (index) {
              final _AvailabilityItem item =
              _availabilityItems[index];

              return Padding(
                padding: EdgeInsets.only(
                  bottom:
                  index == _availabilityItems.length - 1
                      ? 0
                      : 14,
                ),
                child: _AvailabilityCard(
                  item: item,
                  onDirectionsTap: () {
                    _showMessage(
                      'Opening directions for ${item.name}',
                    );
                  },
                ),
              );
            },
          ),
          const SizedBox(height: 22),
          _buildMapPreview(),
        ],
      ),
    );
  }

  Widget _buildMapPreview() {
    return InkWell(
      onTap: () {
        _showMessage('Opening map');
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        height: 132,
        decoration: BoxDecoration(
          color: _surfaceContainerHigh,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _MapPatternPainter(),
              ),
            ),
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.82),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.map_outlined,
                color: _outline,
                size: 34,
              ),
            ),
            const Positioned(
              left: 14,
              bottom: 12,
              child: Text(
                'Indiranagar, Bangalore',
                style: TextStyle(
                  color: _onSurfaceVariant,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActionBar() {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 18,
          sigmaY: 18,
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
              color: Colors.white.withValues(alpha: 0.94),
              border: Border(
                top: BorderSide(
                  color: _outlineVariant.withValues(alpha: 0.35),
                ),
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 28,
                  offset: Offset(0, -10),
                ),
              ],
            ),
            child: Align(
              alignment: Alignment.center,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 1200,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final bool isDesktop =
                        MediaQuery.sizeOf(context).width >= 760;

                    return Row(
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        if (isDesktop) ...[
                          const Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'SELECTED EDITION',
                                  style: TextStyle(
                                    color: _onSurfaceVariant,
                                    fontSize: 10,
                                    letterSpacing: 1.3,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  'Hardcover Collector\'s Ed.',
                                  style: TextStyle(
                                    color: _onSurface,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 18),
                        ],

                        SizedBox(
                          width: 58,
                          height: 52,
                          child: OutlinedButton(
                            onPressed: _isAddingToCart
                                ? null
                                : () {
                              _handleAction(
                                action: _BookAction.cart,
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.zero,
                              side: BorderSide(
                                color: _outlineVariant.withValues(alpha: 0.55),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: _isAddingToCart
                                ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: _primary,
                              ),
                            )
                                : const Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment:
                              MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.shopping_cart_outlined,
                                  size: 20,
                                  color: _onSurfaceVariant,
                                ),
                                SizedBox(height: 1),
                                Text(
                                  'ADD',
                                  style: TextStyle(
                                    color: _onSurfaceVariant,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: SizedBox(
                            height: 52,
                            child: OutlinedButton(
                              onPressed: _isBuying
                                  ? null
                                  : () {
                                _handleAction(
                                  action: _BookAction.buy,
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: _primary,
                                side: const BorderSide(
                                  color: _primary,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: _isBuying
                                  ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: _primary,
                                ),
                              )
                                  : FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Buy @ ₹${widget.buyPrice.toStringAsFixed(0)}',
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          flex: 2,
                          child: SizedBox(
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _isRenting
                                  ? null
                                  : () {
                                _handleAction(
                                  action: _BookAction.rent,
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _primaryContainer,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor:
                                _primaryContainer.withValues(alpha: 0.6),
                                elevation: 6,
                                shadowColor: _primary.withValues(alpha: 0.3),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: _isRenting
                                  ? const SizedBox(
                                width: 19,
                                height: 19,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                                  : Row(
                                mainAxisAlignment:
                                MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.auto_stories_rounded,
                                    size: 20,
                                  ),
                                  SizedBox(width: 7),
                                  Flexible(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        'Rent @ ₹${widget.rentPrice.toStringAsFixed(0)}/day',
                                        maxLines: 1,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BookInformation extends StatelessWidget {
  final bool centered;

  const _BookInformation({
    required this.centered,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            color:
            _BookDetailsScreenState._secondaryContainer
                .withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Text(
            'Self-help',
            style: TextStyle(
              color: Color(0xFF004A6F),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Atomic Habits',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _BookDetailsScreenState._onSurface,
            fontSize: 39,
            height: 1.15,
            letterSpacing: -0.7,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'James Clear',
          textAlign: TextAlign.center,
          style: TextStyle(
            color:
            _BookDetailsScreenState._onSurfaceVariant,
            fontSize: 22,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 22),
        Wrap(
          alignment: centered
              ? WrapAlignment.center
              : WrapAlignment.start,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: const [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.star_rounded,
                  color: _BookDetailsScreenState._starColor,
                ),
                SizedBox(width: 4),
                Text(
                  '4.9',
                  style: TextStyle(
                    color: _BookDetailsScreenState._onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            Text(
              '|',
              style: TextStyle(
                color: _BookDetailsScreenState._outline,
              ),
            ),
            Text(
              '2.5k reviews',
              style: TextStyle(
                color:
                _BookDetailsScreenState._onSurfaceVariant,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '|',
              style: TextStyle(
                color: _BookDetailsScreenState._outline,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.verified_outlined,
                  color: _BookDetailsScreenState._primary,
                  size: 19,
                ),
                SizedBox(width: 5),
                Text(
                  'Community Listed',
                  style: TextStyle(
                    color: _BookDetailsScreenState._primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _ContentCard extends StatelessWidget {
  final Widget child;

  const _ContentCard({
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0x4DBDC8D1),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _ReviewItem extends StatelessWidget {
  const _ReviewItem();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(
            color: _BookDetailsScreenState._surfaceContainerHigh,
            shape: BoxShape.circle,
          ),
          child: ClipOval(
            child: const _NetworkImage(
              imageUrl:
              'https://lh3.googleusercontent.com/aida-public/AB6AXuAo_TDlFjcTmMnoQqPtMOOG9wvHi3xbdgIR7mTMopbC244bp-Y0_a05EETdLSwqSWqD19srWhCU-wt5awkTAa_vmNWtk0wUHS4konNYjlGKEMXCg0F69NZulexvku2mM6EZ2wzvm0KfeDUXCJiKztNOODwMoRC6fKyoBObXYJHWdR5SlNDqBGfEJcI0eh5hdnoSEBFIjW6S9Fc3iEYHTJ5JAP-rWpVpahEw3E0F3VZ8Vj138dyzA95aJA',
            ),
          ),
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Elena Rodriguez',
                      style: TextStyle(
                        color:
                        _BookDetailsScreenState._onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '2 days ago',
                    style: TextStyle(
                      color: _BookDetailsScreenState._outline,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    Icons.star_rounded,
                    color: _BookDetailsScreenState._starColor,
                    size: 17,
                  ),
                  Icon(
                    Icons.star_rounded,
                    color: _BookDetailsScreenState._starColor,
                    size: 17,
                  ),
                  Icon(
                    Icons.star_rounded,
                    color: _BookDetailsScreenState._starColor,
                    size: 17,
                  ),
                  Icon(
                    Icons.star_rounded,
                    color: _BookDetailsScreenState._starColor,
                    size: 17,
                  ),
                  Icon(
                    Icons.star_rounded,
                    color: _BookDetailsScreenState._starColor,
                    size: 17,
                  ),
                ],
              ),
              SizedBox(height: 8),
              Text(
                'The 1% rule changed my perspective on progress. '
                    'A must-read for anyone feeling stuck.',
                style: TextStyle(
                  color: _BookDetailsScreenState
                      ._onSurfaceVariant,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AvailabilityCard extends StatelessWidget {
  final _AvailabilityItem item;
  final VoidCallback onDirectionsTap;

  const _AvailabilityCard({
    required this.item,
    required this.onDirectionsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0x33BDC8D1),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                item.icon,
                color: _BookDetailsScreenState._primary,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  item.name,
                  style: const TextStyle(
                    color: _BookDetailsScreenState._onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Text(
                  'In Stock',
                  style: TextStyle(
                    color: Color(0xFF15803D),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color:
                _BookDetailsScreenState._onSurfaceVariant,
                size: 15,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  item.distance,
                  style: const TextStyle(
                    color: _BookDetailsScreenState
                        ._onSurfaceVariant,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                onPressed: onDirectionsTap,
                style: IconButton.styleFrom(
                  backgroundColor:
                  _BookDetailsScreenState._primaryContainer
                      .withValues(alpha: 0.12),
                  foregroundColor:
                  _BookDetailsScreenState._primary,
                ),
                icon: const Icon(
                  Icons.directions_outlined,
                  size: 20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  final Color color;

  const _GlowCircle({
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(
        sigmaX: 40,
        sigmaY: 40,
      ),
      child: Container(
        width: 220,
        height: 220,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _NetworkImage extends StatelessWidget {
  final String imageUrl;

  const _NetworkImage({
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      loadingBuilder: (
          context,
          child,
          loadingProgress,
          ) {
        if (loadingProgress == null) return child;

        return const ColoredBox(
          color: Color(0xFFEAEFF4),
          child: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Color(0xFF00658E),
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
          color: Color(0xFFEAEFF4),
          child: Center(
            child: Icon(
              Icons.menu_book_rounded,
              color: Color(0xFF00658E),
              size: 44,
            ),
          ),
        );
      },
    );
  }
}

class _MapPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint linePaint = Paint()
      ..color = const Color(0xFFBDC8D1).withValues(alpha: 0.45)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final Path pathOne = Path()
      ..moveTo(0, size.height * 0.25)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.05,
        size.width,
        size.height * 0.35,
      );

    final Path pathTwo = Path()
      ..moveTo(size.width * 0.1, size.height)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.45,
        size.width * 0.8,
        0,
      );

    final Path pathThree = Path()
      ..moveTo(0, size.height * 0.72)
      ..lineTo(size.width, size.height * 0.62);

    canvas
      ..drawPath(pathOne, linePaint)
      ..drawPath(pathTwo, linePaint)
      ..drawPath(pathThree, linePaint);
  }

  @override
  bool shouldRepaint(
      covariant CustomPainter oldDelegate,
      ) {
    return false;
  }
}

class _AvailabilityItem {
  final String name;
  final String distance;
  final IconData icon;

  const _AvailabilityItem({
    required this.name,
    required this.distance,
    required this.icon,
  });
}

enum _BookAction {
  cart,
  buy,
  rent,
}
