import 'package:flutter/material.dart';

import '../../domain/models/onboarding_model.dart';

class OnboardingPage extends StatefulWidget {
  final OnboardingModel item;
  final int pageIndex;
  final bool isActive;

  const OnboardingPage({
    required this.item,
    required this.pageIndex,
    required this.isActive,
    super.key,
  });

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _floatingAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    final CurvedAnimation curvedAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _fadeAnimation = curvedAnimation;

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(curvedAnimation);

    _floatingAnimation = Tween<double>(
      begin: -6,
      end: 6,
    ).animate(curvedAnimation);

    if (widget.isActive) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant OnboardingPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isActive && !oldWidget.isActive) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool compactHeight = constraints.maxHeight < 600;

            return SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: Padding(
                  padding: EdgeInsets.only(
                    top: compactHeight ? 4 : 12,
                    bottom: 16,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildIllustration(
                        context,
                        compactHeight: compactHeight,
                      ),
                      SizedBox(height: compactHeight ? 12 : 22),
                      _buildTextContent(context),
                      if (widget.item.showRentalCards) ...[
                        SizedBox(height: compactHeight ? 14 : 22),
                        const _RentalCards(),
                      ],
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

  Widget _buildIllustration(
      BuildContext context, {
        required bool compactHeight,
      }) {
    final double frameSize = compactHeight ? 245 : 315;

    return AnimatedBuilder(
      animation: _floatingAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _floatingAnimation.value),
          child: child,
        );
      },
      child: SizedBox(
        width: double.infinity,
        height: frameSize,
        child: Center(
          child: SizedBox.square(
            dimension: frameSize,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                _ImageGlow(size: frameSize * 0.82),
                _NormalizedAssetImage(
                  imagePath: widget.item.image,
                  pageIndex: widget.pageIndex,
                ),
                if (widget.pageIndex == 1) ...[
                  const Positioned(
                    left: 0,
                    top: 58,
                    child: _GuaranteeCard(),
                  ),
                  const Positioned(
                    right: 0,
                    bottom: 4,
                    child: _StandardRentalCard(),
                  ),
                ],
                if (widget.pageIndex == 3 &&
                    MediaQuery.sizeOf(context).width >= 600)
                  const Positioned(
                    right: 0,
                    bottom: 8,
                    child: _CafeLocationCard(),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextContent(BuildContext context) {
    final bool isTablet = MediaQuery.sizeOf(context).width >= 600;

    return Column(
      children: [
        Text(
          widget.item.title.replaceAll('\n', ' '),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: const Color(0xFF102A3A),
            fontSize: isTablet ? 32 : 27,
            height: 1.18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 390),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              widget.item.subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF3E4850),
                fontSize: 15,
                height: 1.5,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NormalizedAssetImage extends StatelessWidget {
  final String imagePath;
  final int pageIndex;

  const _NormalizedAssetImage({
    required this.imagePath,
    required this.pageIndex,
  });

  double get _scale {
    switch (pageIndex) {
      case 0:
        return 1.02;
      case 1:
        return 1.06;
      case 2:
        return 1.02;
      case 3:
        return 1.08;
      default:
        return 1;
    }
  }

  EdgeInsets get _padding {
    switch (pageIndex) {
      case 0:
        return const EdgeInsets.all(4);
      case 1:
        return const EdgeInsets.all(18);
      case 2:
        return const EdgeInsets.all(10);
      case 3:
        return const EdgeInsets.all(6);
      default:
        return EdgeInsets.zero;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Padding(
        padding: _padding,
        child: Transform.scale(
          scale: _scale,
          alignment: Alignment.center,
          child: Image.asset(
            imagePath,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.contain,
            alignment: Alignment.center,
            filterQuality: FilterQuality.high,
            errorBuilder: _buildImageError,
          ),
        ),
      ),
    );
  }

  Widget _buildImageError(
      BuildContext context,
      Object error,
      StackTrace? stackTrace,
      ) {
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFE4E9EE),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Icon(
        Icons.broken_image_outlined,
        color: Color(0xFF00658E),
        size: 72,
      ),
    );
  }
}

class _ImageGlow extends StatelessWidget {
  final double size;

  const _ImageGlow({
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            Color(0x2635B6F6),
            Color(0x0035B6F6),
          ],
        ),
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
      height: 98,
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
          const SizedBox(height: 3),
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

class _GuaranteeCard extends StatelessWidget {
  const _GuaranteeCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2000658E),
            blurRadius: 16,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.verified_rounded,
            color: Color(0xFF00658E),
            size: 19,
          ),
          SizedBox(width: 7),
          Text(
            'Best Price Guarantee',
            style: TextStyle(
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

class _StandardRentalCard extends StatelessWidget {
  const _StandardRentalCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2000658E),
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

class _CafeLocationCard extends StatelessWidget {
  const _CafeLocationCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A00658E),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.location_on_rounded,
            color: Color(0xFF00658E),
            size: 21,
          ),
          SizedBox(width: 7),
          Text(
            'Library Square Caf\u00E9',
            style: TextStyle(
              color: Color(0xFF102A3A),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}