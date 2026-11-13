// lib/ReturnBookScreen/screens/return_book_screen.dart

import 'dart:ui';

import 'package:flutter/material.dart';

enum ReturnMethod {
  cafeDrop,
  homePickup,
}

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
    this.bookImageUrl =
    'https://lh3.googleusercontent.com/aida-public/AB6AXuAcEnyoP048Va6fL9cbHcE_FPB55K2T1YFwuht9oYuJBMUt1UtzYt1blLbYVwIkAyQr4m5WM6HwcHtCR6yBJ_2VxDA3UJYAaSBXBBOQuLrtHF7Mri4lEFFRvsPUtUNmc1m51EuomWUPMQa8R4ALvm4kkW-p4LHtlJI8oLLhzCMGNtD9oA1rJu2n5aWt3mk2jEDP_KBTuy4vY28htEuN8jf2MWrNqcLPXe37UztgdgrLeXgGmwzseRA6gQ',
  });

  @override
  State<ReturnBookScreen> createState() =>
      _ReturnBookScreenState();
}

class _ReturnBookScreenState extends State<ReturnBookScreen> {
  static const Color primary = Color(0xFF00658E);
  static const Color primaryContainer = Color(0xFF35B6F6);
  static const Color secondary = Color(0xFF006495);
  static const Color secondaryContainer = Color(0xFF5ABCFF);
  static const Color tertiaryContainer = Color(0xFF64B3EC);
  static const Color background = Color(0xFFF6FAFF);
  static const Color surfaceContainer = Color(0xFFEAEFF4);
  static const Color surfaceContainerHigh = Color(0xFFE4E9EE);
  static const Color outline = Color(0xFF6E7881);
  static const Color outlineVariant = Color(0xFFBDC8D1);
  static const Color onSurface = Color(0xFF171C20);
  static const Color onSurfaceVariant = Color(0xFF3E4850);

  ReturnMethod _selectedMethod = ReturnMethod.cafeDrop;
  bool _isSubmitting = false;

  Future<void> _confirmReturn() async {
    if (_isSubmitting) return;

    setState(() {
      _isSubmitting = true;
    });

    await Future<void>.delayed(
      const Duration(milliseconds: 900),
    );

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
          content: Text(
            'Return confirmed using $method',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _handleBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  24,
                  20,
                  32,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 700,
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        _buildBookSummary(),
                        const SizedBox(height: 30),
                        _buildReturnMethods(),
                        const SizedBox(height: 28),
                        _buildCommunityCard(),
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

  Widget _buildTopBar() {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 14,
          sigmaY: 14,
        ),
        child: Container(
          height: 66,
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
          ),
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
          child: Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _handleBack,
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    size: 21,
                  ),
                  label: const Text(
                    'Back',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                    ),
                  ),
                ),
              ),
              const Text(
                'Return Book',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: primary,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBookSummary() {
    return _GlassCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _NetworkBookImage(
            imageUrl: widget.bookImageUrl,
            width: 96,
            height: 144,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 4,
              ),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  const Text(
                    'CURRENTLY BORROWED',
                    style: TextStyle(
                      color: primary,
                      fontSize: 10,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    widget.bookTitle,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: onSurface,
                      fontSize: 22,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    widget.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: onSurfaceVariant,
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        color: outline,
                        size: 17,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          widget.dueText,
                          style: const TextStyle(
                            color: outline,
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

  Widget _buildReturnMethods() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Choose Return Method',
          style: TextStyle(
            color: onSurface,
            fontSize: 23,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 16),
        _ReturnMethodCard(
          selected:
          _selectedMethod == ReturnMethod.cafeDrop,
          icon: Icons.local_cafe_outlined,
          iconColor: primary,
          iconBackground:
          primaryContainer.withValues(alpha: 0.16),
          title: 'Drop at Café',
          subtitle: 'Nearest Partner: Blue Bottle, Soho',
          onTap: () {
            setState(() {
              _selectedMethod = ReturnMethod.cafeDrop;
            });
          },
          child: _buildCafeDetails(),
        ),
        const SizedBox(height: 14),
        _ReturnMethodCard(
          selected:
          _selectedMethod == ReturnMethod.homePickup,
          icon: Icons.local_shipping_outlined,
          iconColor: secondary,
          iconBackground:
          secondaryContainer.withValues(alpha: 0.18),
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

  Widget _buildCafeDetails() {
    return AnimatedCrossFade(
      duration: const Duration(milliseconds: 220),
      crossFadeState:
      _selectedMethod == ReturnMethod.cafeDrop
          ? CrossFadeState.showFirst
          : CrossFadeState.showSecond,
      firstChild: Padding(
        padding: const EdgeInsets.only(top: 18),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: double.infinity,
                height: 132,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.network(
                        'https://lh3.googleusercontent.com/aida-public/AB6AXuBFQHkziO0ojFemacHTozLRkvfUwm_6NLzJ926oAfd595dnyrePifsrd8muzVABFWQaH5xIlMLnwDQS7vF-pJbZQZcJBK-rB_QjpHuSPBQRAywcQLpAtF4zkEyoVZkTxkdB7iZT0W_zQOQI4PtGcuywET6CG_GLQMaMJQivyO0UZZdd7Kpj0XFdDREVVRwztaC4CDLsmha2uGEa4GgWQI9P9lmog-H0eyjGf-cu1-WaPQLuywNQNSR2qg',
                        fit: BoxFit.cover,
                        errorBuilder: (
                            context,
                            error,
                            stackTrace,
                            ) {
                          return const ColoredBox(
                            color: surfaceContainerHigh,
                            child: Center(
                              child: Icon(
                                Icons.map_outlined,
                                color: primary,
                                size: 42,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Positioned(
                      left: 10,
                      bottom: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          borderRadius:
                          BorderRadius.circular(8),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x22000000),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Text(
                          '0.4 miles away',
                          style: TextStyle(
                            color: onSurface,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Open until 9:00 PM today',
              style: TextStyle(
                color: outline,
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
      secondChild: const SizedBox.shrink(),
    );
  }

  Widget _buildCommunityCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: primaryContainer.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: primaryContainer.withValues(alpha: 0.22),
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: -18,
            bottom: -30,
            child: Transform.rotate(
              angle: 0.18,
              child: Icon(
                Icons.auto_stories_rounded,
                size: 115,
                color: primary.withValues(alpha: 0.05),
              ),
            ),
          ),
          const Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.volunteer_activism_rounded,
                    color: primary,
                    size: 23,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Sharing is Caring',
                    style: TextStyle(
                      color: primary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 11),
              Text(
                'By returning your book on time, you are keeping the café\'s collective library alive. Another reader is already waiting to discover this story!',
                style: TextStyle(
                  color: onSurfaceVariant,
                  fontSize: 14,
                  height: 1.55,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar() {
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
              14,
              20,
              12,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.92),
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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              primaryContainer,
                              primary,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x3300658E),
                              blurRadius: 16,
                              offset: Offset(0, 7),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(30),
                          child: InkWell(
                            onTap: _isSubmitting
                                ? null
                                : _confirmReturn,
                            borderRadius: BorderRadius.circular(30),
                            child: Center(
                              child: _isSubmitting
                                  ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  color: Colors.white,
                                ),
                              )
                                  : const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Confirm Return',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  Icon(
                                    Icons.check_circle_outline_rounded,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'You will earn 15 Community Points for this return',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: outline,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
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

class _ReturnMethodCard extends StatelessWidget {
  final bool selected;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String subtitle;
  final String? badgeText;
  final VoidCallback onTap;
  final Widget? child;

  const _ReturnMethodCard({
    required this.selected,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badgeText,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: selected
            ? const Color(0xFFF9FDFF)
            : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: selected
              ? _ReturnBookScreenState.primaryContainer
              : _ReturnBookScreenState.outlineVariant,
          width: selected ? 2 : 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: iconBackground,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        color: iconColor,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            crossAxisAlignment:
                            WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 5,
                            children: [
                              Text(
                                title,
                                style: const TextStyle(
                                  color:
                                  _ReturnBookScreenState
                                      .onSurface,
                                  fontSize: 15,
                                  fontWeight:
                                  FontWeight.w700,
                                ),
                              ),
                              if (badgeText != null)
                                Container(
                                  padding:
                                  const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                    _ReturnBookScreenState
                                        .tertiaryContainer
                                        .withValues(alpha: 0.28),
                                    borderRadius:
                                    BorderRadius.circular(
                                      30,
                                    ),
                                  ),
                                  child: Text(
                                    badgeText!,
                                    style: const TextStyle(
                                      color:
                                      Color(0xFF004466),
                                      fontSize: 9,
                                      fontWeight:
                                      FontWeight.w800,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subtitle,
                            style: const TextStyle(
                              color:
                              _ReturnBookScreenState
                                  .outline,
                              fontSize: 11,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedSwitcher(
                      duration:
                      const Duration(milliseconds: 180),
                      child: selected
                          ? const Icon(
                        Icons.check_circle_rounded,
                        key: ValueKey('selected'),
                        color:
                        _ReturnBookScreenState.primary,
                        size: 24,
                      )
                          : const Icon(
                        Icons
                            .radio_button_unchecked_rounded,
                        key: ValueKey('unselected'),
                        color: _ReturnBookScreenState
                            .outlineVariant,
                        size: 24,
                      ),
                    ),
                  ],
                ),
                ?child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final Widget child;

  const _GlassCard({
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 12,
          sigmaY: 12,
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.74),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFE0E8ED),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 16,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class _NetworkBookImage extends StatelessWidget {
  final String imageUrl;
  final double width;
  final double height;

  const _NetworkBookImage({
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
              color: _ReturnBookScreenState.surfaceContainer,
              child: Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: _ReturnBookScreenState.primary,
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
              color: _ReturnBookScreenState.surfaceContainer,
              child: Center(
                child: Icon(
                  Icons.menu_book_rounded,
                  color: _ReturnBookScreenState.primary,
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