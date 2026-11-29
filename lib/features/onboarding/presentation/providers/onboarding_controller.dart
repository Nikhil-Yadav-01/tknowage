import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/local_storage.dart';
import '../../domain/models/onboarding_state.dart';

/// Riverpod controller managing onboarding pages and progression.
class OnboardingController extends AutoDisposeNotifier<OnboardingState> {
  @override
  OnboardingState build() {
    const defaults = OnboardingState();
    final savedStep = LocalStorage.onboardingStep.clamp(0, defaults.totalPages - 1);
    return OnboardingState(currentPage: savedStep);
  }

  void setPage(int index) {
    if (index < 0 || index >= state.totalPages) return;
    state = state.copyWith(currentPage: index);
    LocalStorage.setOnboardingStep(index);
  }

  void nextPage() {
    if (state.currentPage < state.totalPages - 1) {
      final next = state.currentPage + 1;
      state = state.copyWith(currentPage: next);
      LocalStorage.setOnboardingStep(next);
    }
  }

  void skipToLast() {
    final last = state.totalPages - 1;
    state = state.copyWith(currentPage: last);
    LocalStorage.setOnboardingStep(last);
  }
}

/// Provider for OnboardingController.
final onboardingControllerProvider =
    AutoDisposeNotifierProvider<OnboardingController, OnboardingState>(
  OnboardingController.new,
);
