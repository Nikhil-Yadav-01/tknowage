import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_durations.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/storage/local_storage.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/primary_button.dart';
import '../domain/models/onboarding_model.dart';
import 'providers/onboarding_controller.dart';
import 'widgets/onboarding_bottom_caption.dart';
import 'widgets/onboarding_header.dart';
import 'widgets/onboarding_page_content.dart';
import 'widgets/onboarding_secondary_button.dart';
import 'widgets/page_indicator.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    final initialPage = ref.read(onboardingControllerProvider).currentPage;
    _pageController = PageController(initialPage: initialPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    ref.read(onboardingControllerProvider.notifier).setPage(index);
  }

  Future<void> _handleNext() async {
    final state = ref.read(onboardingControllerProvider);
    if (state.isLastPage) {
      _openSignupScreen();
      return;
    }

    ref.read(onboardingControllerProvider.notifier).nextPage();
    await _pageController.nextPage(
      duration: AppDurations.pageTransition,
      curve: AppDurations.defaultCurve,
    );
  }

  Future<void> _handleSkip() async {
    final state = ref.read(onboardingControllerProvider);
    ref.read(onboardingControllerProvider.notifier).skipToLast();
    await _pageController.animateToPage(
      state.totalPages - 1,
      duration: AppDurations.pageTransition,
      curve: AppDurations.defaultCurve,
    );
  }

  void _openSignupScreen() {
    LocalStorage.markOnboardingCompleted();
    AppNavigator.toSignup(context);
  }

  void _openLoginScreen() {
    LocalStorage.markOnboardingCompleted();
    AppNavigator.toLogin(context, clearStack: true);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingControllerProvider);
    final OnboardingModel currentPage = state.currentModel;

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
                        isLastPage: state.isLastPage,
                        onSkip: _handleSkip,
                      ),
                      Expanded(
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: state.totalPages,
                          onPageChanged: _onPageChanged,
                          physics: const BouncingScrollPhysics(),
                          itemBuilder: (context, index) {
                            return OnboardingPageContent(
                              model: state.pages[index],
                              pageIndex: index,
                              isTablet: isTablet,
                            );
                          },
                        ),
                      ),
                      PageIndicator(
                        currentPage: state.currentPage,
                        pageCount: state.totalPages,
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
                          currentPage: state.currentPage,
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
