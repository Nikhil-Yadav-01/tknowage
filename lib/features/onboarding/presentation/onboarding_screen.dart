// lib/OnbordingScreen/screens/onboarding_screen.dart

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/design/app_durations.dart';
import '../../auth/presentation/login_screen.dart';
import '../domain/models/onboarding_model.dart';
import 'widgets/page_indicator.dart';
import '../../../shared/presentation/components/primary_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const Color _backgroundColor = AppColors.backgroundAlt;
  static const Color _primaryColor = AppColors.primaryLight;
  static const Color _secondaryColor = AppColors.primary;
  static const Color _darkTextColor = Color(0xFF102A3A);
  static const Color _bodyTextColor = AppColors.bodyText;

  final PageController _pageController = PageController();
  int _currentPage = 0;

  bool get _isLastPage => _currentPage == onboardingPages.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentPage = index;
    });
  }

  Future<void> _handleNext() async {
    if (_isLastPage) {
      _openLoginScreen();
      return;
    }

    await _pageController.nextPage(
      duration: AppDurations.pageTransition,
      curve: AppDurations.defaultCurve,
    );
  }

  Future<void> _handleSkip() async {
    await _pageController.animateToPage(
      onboardingPages.length - 1,
      duration: AppDurations.pageTransition,
      curve: AppDurations.defaultCurve,
    );
  }

  void _openLoginScreen() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (context) => const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final OnboardingModel currentPage = onboardingPages[_currentPage];

    return Scaffold(
      backgroundColor: _backgroundColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool isTablet = constraints.maxWidth >= 600;
            final double maxWidth = isTablet ? 520 : constraints.maxWidth;

            return Center(
              child: SizedBox(
                width: maxWidth,
                height: constraints.maxHeight,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isTablet ? 32 : 20,
                  ),
                  child: Column(
                    children: [
                      _buildHeader(),
                      Expanded(
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: onboardingPages.length,
                          onPageChanged: _onPageChanged,
                          physics: const BouncingScrollPhysics(),
                          itemBuilder: (context, index) {
                            return _OnboardingPageContent(
                              model: onboardingPages[index],
                              pageIndex: index,
                              isTablet: isTablet,
                            );
                          },
                        ),
                      ),
                      PageIndicator(
                        currentPage: _currentPage,
                        pageCount: onboardingPages.length,
                      ),
                      const SizedBox(height: 28),
                      PrimaryButton(
                        text: currentPage.buttonText,
                        onPressed: _handleNext,
                      ),
                      if (currentPage.showSecondaryButton) ...[
                        const SizedBox(height: 12),
                        _buildSecondaryButton(
                          currentPage.secondaryButtonText,
                        ),
                      ],
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: _buildBottomCaption(),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 64,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'T9A',
            style: TextStyle(
              color: _secondaryColor,
              fontSize: 23,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),
          AnimatedOpacity(
            opacity: _isLastPage ? 0 : 1,
            duration: const Duration(milliseconds: 300),
            child: IgnorePointer(
              ignoring: _isLastPage,
              child: TextButton(
                onPressed: _handleSkip,
                child: const Text(
                  'Skip',
                  style: TextStyle(
                    color: _bodyTextColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecondaryButton(String text) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton(
        onPressed: _openLoginScreen,
        style: OutlinedButton.styleFrom(
          foregroundColor: _secondaryColor,
          backgroundColor: Colors.white.withValues(alpha: 0.18),
          side: const BorderSide(
            color: Color(0x6635B6F6),
            width: 1.2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomCaption() {
    String? text;
    IconData? icon;

    if (_currentPage == 2) {
      text = '42 caf\u00E9s near you in London';
      icon = Icons.location_on_outlined;
    }

    if (_currentPage == 3) {
      text = 'Available in 12 cities across the UK';
      icon = Icons.info_outline_rounded;
    }

    if (text == null || icon == null) {
      return const SizedBox(
        key: ValueKey<String>('empty-caption'),
        height: 52,
      );
    }

    return SizedBox(
      key: ValueKey<int>(_currentPage),
      height: 52,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 14,
            color: const Color(0xFF6E7881),
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: Color(0xFF6E7881),
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingPageContent extends StatefulWidget {
  final OnboardingModel model;
  final int pageIndex;
  final bool isTablet;

  const _OnboardingPageContent({
    required this.model,
    required this.pageIndex,
    required this.isTablet,
  });

  @override
  State<_OnboardingPageContent> createState() =>
      _OnboardingPageContentState();
}

class _OnboardingPageContentState extends State<_OnboardingPageContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatingController;
  late final Animation<double> _floatingAnimation;

  @override
  void initState() {
    super.initState();

    _floatingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _floatingAnimation = Tween<double>(
      begin: -7,
      end: 7,
    ).animate(
      CurvedAnimation(
        parent: _floatingController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _floatingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool compact = constraints.maxHeight < 570;
        final double imageHeight = _imageHeight(
          availableHeight: constraints.maxHeight,
          compact: compact,
        );

        return SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: double.infinity,
                  height: imageHeight,
                  child: _buildImageSection(),
                ),
                SizedBox(height: compact ? 12 : 20),
                _buildTitle(),
                const SizedBox(height: 12),
                _buildSubtitle(),
                if (widget.model.showRentalCards) ...[
                  SizedBox(height: compact ? 14 : 22),
                  const _RentalCards(),
                ],
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  double _imageHeight({
    required double availableHeight,
    required bool compact,
  }) {
    if (widget.pageIndex == 1) {
      return compact ? 210 : 260;
    }

    return compact ? 230 : 310;
  }

  Widget _buildImageSection() {
    if (widget.pageIndex == 0) {
      return _buildPageOneImage();
    }

    if (widget.pageIndex == 1) {
      return _buildPageTwoImage();
    }

    if (widget.pageIndex == 2) {
      return _buildFloatingAsset();
    }

    return _buildPageFourImage();
  }

  Widget _buildPageOneImage() {
    return AnimatedBuilder(
      animation: _floatingAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _floatingAnimation.value),
          child: child,
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFE4E9EE),
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A00658E),
              blurRadius: 40,
              offset: Offset(0, 20),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Image.asset(
            widget.model.image,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            errorBuilder: _buildMissingImage,
          ),
        ),
      ),
    );
  }

  Widget _buildPageTwoImage() {
    return AnimatedBuilder(
      animation: _floatingAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _floatingAnimation.value),
          child: child,
        );
      },
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          _buildGlow(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Image.asset(
              widget.model.image,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              errorBuilder: _buildMissingImage,
            ),
          ),
          const Positioned(
            top: 38,
            left: 0,
            child: _SmallGlassCard(
              icon: Icons.verified_rounded,
              text: 'Best Price Guarantee',
            ),
          ),
          const Positioned(
            right: 0,
            bottom: 0,
            child: _RentalPriceCard(),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingAsset() {
    return AnimatedBuilder(
      animation: _floatingAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _floatingAnimation.value),
          child: child,
        );
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          _buildGlow(),
          Image.asset(
            widget.model.image,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            errorBuilder: _buildMissingImage,
          ),
        ],
      ),
    );
  }

  Widget _buildPageFourImage() {
    return AnimatedBuilder(
      animation: _floatingAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _floatingAnimation.value),
          child: child,
        );
      },
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Image.asset(
            widget.model.image,
            width: double.maxFinite,
            height: double.infinity,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            errorBuilder: _buildMissingImage,
          ),
          if (widget.isTablet)
            const Positioned(
              right: 0,
              bottom: 8,
              child: _SmallGlassCard(
                icon: Icons.location_on_rounded,
                text: 'Library Square Caf\u00E9',
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGlow() {
    return Container(
      width: 260,
      height: 260,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            Color(0x3035B6F6),
            Color(0x0035B6F6),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      widget.model.title.replaceAll('\n', ' '),
      textAlign: TextAlign.center,
      style: TextStyle(
        color: const Color(0xFF102A3A),
        fontSize: widget.isTablet ? 32 : 25,
        height: 1.18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
      ),
    );
  }

  Widget _buildSubtitle() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 390),
      child: Text(
        widget.model.subtitle,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xFF3E4850),
          fontSize: 14,
          height: 1.5,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }

  Widget _buildMissingImage(
      BuildContext context,
      Object error,
      StackTrace? stackTrace,
      ) {
    return Container(
      color: const Color(0xFFE4E9EE),
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.broken_image_outlined,
            color: Color(0xFF00658E),
            size: 50,
          ),
          const SizedBox(height: 8),
          Text(
            widget.model.image,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF00658E),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _RentalCards extends StatelessWidget {
  const _RentalCards();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: _RentalPlanCard(
            icon: Icons.schedule_rounded,
            title: '7-Day Sprint',
            subtitle: 'Perfect for quick reads',
            active: true,
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: _RentalPlanCard(
            icon: Icons.auto_stories_rounded,
            title: '30-Day Deep Dive',
            subtitle: 'Take your time',
          ),
        ),
      ],
    );
  }
}

class _RentalPlanCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool active;

  const _RentalPlanCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 94,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.68),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: active
              ? const Color(0x5535B6F6)
              : const Color(0x80E0E8ED),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1400658E),
            blurRadius: 16,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: active
                ? const Color(0xFF35B6F6)
                : const Color(0xFF006494),
            size: 22,
          ),
          const Spacer(),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF171C20),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF3E4850),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallGlassCard extends StatelessWidget {
  final IconData icon;
  final String text;

  const _SmallGlassCard({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1800658E),
            blurRadius: 16,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: const Color(0xFF00658E),
            size: 19,
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: Color(0xFF3E4850),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _RentalPriceCard extends StatelessWidget {
  const _RentalPriceCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.84),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A00658E),
            blurRadius: 16,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: Color(0xFF5ABCFF),
            child: Icon(
              Icons.event_outlined,
              color: Colors.white,
              size: 19,
            ),
          ),
          SizedBox(width: 9),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'STANDARD RENTAL',
                style: TextStyle(
                  color: Color(0xFF3E4850),
                  fontSize: 8,
                  letterSpacing: 0.7,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 2),
              Text(
                '\$0.50 / day',
                style: TextStyle(
                  color: Color(0xFF00658E),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

