import 'package:flutter/material.dart';

import '../../../core/design/app_durations.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/primary_button.dart';
import '../../auth/presentation/login_screen.dart';
import '../domain/models/onboarding_model.dart';
import 'widgets/onboarding_bottom_caption.dart';
import 'widgets/onboarding_header.dart';
import 'widgets/onboarding_page_content.dart';
import 'widgets/onboarding_secondary_button.dart';
import 'widgets/page_indicator.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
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
      MaterialPageRoute<void>(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final OnboardingModel currentPage = onboardingPages[_currentPage];

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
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
                  padding: EdgeInsets.symmetric(horizontal: isTablet ? 32 : 20),
                  child: Column(
                    children: [
                      OnboardingHeader(
                        isLastPage: _isLastPage,
                        onSkip: _handleSkip,
                      ),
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
                        OnboardingSecondaryButton(
                          text: currentPage.secondaryButtonText,
                          onPressed: _openLoginScreen,
                        ),
                      ],
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: OnboardingBottomCaption(
                          currentPage: _currentPage,
                        ),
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
}
