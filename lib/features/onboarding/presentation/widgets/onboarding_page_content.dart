import 'package:flutter/material.dart';
import 'package:tknowage/features/onboarding/presentation/widgets/rental_cards.dart';
import 'package:tknowage/features/onboarding/presentation/widgets/rental_price_card.dart';

import '../../domain/models/onboarding_model.dart';
import 'glass_card.dart';

class OnboardingPageContent extends StatefulWidget {
  final OnboardingModel model;
  final int pageIndex;
  final bool isTablet;

  const OnboardingPageContent({
    super.key,
    required this.model,
    required this.pageIndex,
    required this.isTablet,
  });

  @override
  State<OnboardingPageContent> createState() =>
      OnboardingPageContentState();
}

class OnboardingPageContentState extends State<OnboardingPageContent>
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
                  const RentalCards(),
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
            child: SmallGlassCard(
              icon: Icons.verified_rounded,
              text: 'Best Price Guarantee',
            ),
          ),
          const Positioned(
            right: 0,
            bottom: 0,
            child: RentalPriceCard(),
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
              child: SmallGlassCard(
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
