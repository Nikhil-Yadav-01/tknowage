import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/onboarding_state.dart';

/// Riverpod controller managing onboarding pages and progression.
class OnboardingController extends AutoDisposeNotifier<OnboardingState> {
  @override
  OnboardingState build() {
    return const OnboardingState();
  }

  void setPage(int index) {
    if (index < 0 || index >= state.totalPages) return;
    state = state.copyWith(currentPage: index);
  }

  void nextPage() {
    if (state.currentPage < state.totalPages - 1) {
      state = state.copyWith(currentPage: state.currentPage + 1);
    }
  }

  void skipToLast() {
    state = state.copyWith(currentPage: state.totalPages - 1);
  }
}

/// Provider for OnboardingController.
final onboardingControllerProvider =
    AutoDisposeNotifierProvider<OnboardingController, OnboardingState>(
  OnboardingController.new,
);
