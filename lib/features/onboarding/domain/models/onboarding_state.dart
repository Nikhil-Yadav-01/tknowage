import 'onboarding_model.dart';

/// Pure Dart domain model representing onboarding walkthrough state.
class OnboardingState {
  final int currentPage;
  final List<OnboardingModel> pages;

  const OnboardingState({
    this.currentPage = 0,
    this.pages = onboardingPages,
  });

  int get totalPages => pages.length;

  bool get isLastPage => currentPage == totalPages - 1;

  OnboardingModel get currentModel => pages[currentPage.clamp(0, totalPages - 1)];

  OnboardingState copyWith({
    int? currentPage,
    List<OnboardingModel>? pages,
  }) {
    return OnboardingState(
      currentPage: currentPage ?? this.currentPage,
      pages: pages ?? this.pages,
    );
  }
}
