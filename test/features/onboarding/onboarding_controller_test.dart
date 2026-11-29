import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/storage/local_storage.dart';
import 'package:tknowage/features/onboarding/presentation/providers/onboarding_controller.dart';

void main() {
  group('OnboardingController Tests', () {
    late ProviderContainer container;

    setUp(() {
      LocalStorage.reset();
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
      LocalStorage.reset();
    });

    test('initial state defaults to first page (page 0)', () {
      final state = container.read(onboardingControllerProvider);

      expect(state.currentPage, 0);
      expect(state.totalPages, 4);
      expect(state.isLastPage, false);
      expect(state.currentModel.buttonText, 'Next');
    });

    test('setPage updates current page within bounds and ignores out-of-bounds',
        () {
      final controller = container.read(onboardingControllerProvider.notifier);

      controller.setPage(2);
      expect(container.read(onboardingControllerProvider).currentPage, 2);

      controller.setPage(10); // Out of bounds high
      expect(container.read(onboardingControllerProvider).currentPage, 2);

      controller.setPage(-1); // Out of bounds low
      expect(container.read(onboardingControllerProvider).currentPage, 2);
    });

    test('nextPage increments page up to last page', () {
      final controller = container.read(onboardingControllerProvider.notifier);

      controller.nextPage();
      expect(container.read(onboardingControllerProvider).currentPage, 1);

      controller.nextPage();
      expect(container.read(onboardingControllerProvider).currentPage, 2);

      controller.nextPage();
      expect(container.read(onboardingControllerProvider).currentPage, 3);
      expect(container.read(onboardingControllerProvider).isLastPage, true);

      controller.nextPage(); // Should not exceed last page
      expect(container.read(onboardingControllerProvider).currentPage, 3);
    });

    test('skipToLast navigates directly to final onboarding slide', () {
      final controller = container.read(onboardingControllerProvider.notifier);

      controller.skipToLast();
      final state = container.read(onboardingControllerProvider);

      expect(state.currentPage, 3);
      expect(state.isLastPage, true);
      expect(state.currentModel.buttonText, 'Get Started');
      expect(state.currentModel.showSecondaryButton, true);
    });
  });
}
