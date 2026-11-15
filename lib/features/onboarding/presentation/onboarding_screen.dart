import 'package:flutter/material.dart';
import 'package:tknowage/features/onboarding/presentation/widgets/onboarding_page_content.dart';
import 'package:tknowage/features/onboarding/presentation/widgets/rental_price_card.dart';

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
  static const Color _secondaryColor = AppColors.primary;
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
                            return OnboardingPageContent(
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
