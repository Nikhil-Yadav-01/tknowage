import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/context_extensions.dart';
import 'providers/signup_controller.dart';
import 'widgets/auth_stepper.dart';
import 'widgets/signup_flow_actions.dart';
import 'widgets/signup_form_controllers.dart';
import 'widgets/signup_step_pages.dart';
import 'widgets/signup_top_bar.dart';

class SignupScreen extends ConsumerStatefulWidget {
  final VoidCallback? onLogin;
  final VoidCallback? onCompleteKyc;
  final VoidCallback? onExploreBooks;

  const SignupScreen({
    this.onLogin,
    this.onCompleteKyc,
    this.onExploreBooks,
    super.key,
  });

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen>
    with TickerProviderStateMixin {
  static const int totalSteps = 5;

  final SignupFormControllers _formControllers = SignupFormControllers();
  late final PageController _pageController;
  late final AnimationController _successFloatController;
  late final Animation<double> _successFloatAnimation;
  late final SignupFlowCoordinator _flow;
  bool _isStartingKyc = false;
  bool _step1Attempted = false;
  bool _step2Attempted = false;

  @override
  void initState() {
    super.initState();
    final initial = ref.read(signupControllerProvider);
    _formControllers.initFromState(initial);
    _pageController = PageController(
      initialPage: (initial.currentStep - 1).clamp(0, totalSteps - 1),
    );
    _successFloatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _successFloatAnimation = Tween<double>(begin: -10, end: 10).animate(
      CurvedAnimation(parent: _successFloatController, curve: Curves.easeInOut),
    );
    _flow = SignupFlowCoordinator(
      ref: ref,
      controllers: _formControllers,
      pageController: _pageController,
      totalSteps: totalSteps,
      isStartingKyc: () => _isStartingKyc,
      setStartingKyc: (value) => setState(() => _isStartingKyc = value),
      onLogin: widget.onLogin,
      onCompleteKyc: widget.onCompleteKyc,
      onExploreBooks: widget.onExploreBooks,
      onStepValidationAttempted: (step) {
        if (step == 1 && !_step1Attempted) {
          setState(() => _step1Attempted = true);
        } else if (step == 2 && !_step2Attempted) {
          setState(() => _step2Attempted = true);
        }
      },
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _successFloatController.dispose();
    _formControllers.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(signupControllerProvider);
    final controller = ref.read(signupControllerProvider.notifier);
    final rolesAsync = ref.watch(authRolesProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (state.isLastStep) {
          SystemNavigator.pop();
          return;
        }
        _flow.goBack(context);
      },
      child: Scaffold(
        backgroundColor: context.theme.scaffoldBackgroundColor,
        body: Stack(
        fit: StackFit.expand,
        children: [
          const SignupBackgroundGlow(),
          Positioned.fill(
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxHeight <= 1.0 || constraints.maxWidth <= 1.0) {
                    return const SizedBox.shrink();
                  }
                  return Column(
                    children: [
                      SignupTopBar(
                        currentStep: state.currentStep,
                        totalSteps: totalSteps,
                        showBack: state.currentStep > 1 && !state.isLastStep,
                        onBack: () => _flow.goBack(context),
                      ),
                      if (!state.isLastStep)
                        AuthStepper(
                          currentStep: state.currentStep,
                          totalSteps: totalSteps,
                          stepTitle: state.stepTitle,
                        ),
                      Expanded(
                        child: SignupStepPages(
                          pageController: _pageController,
                          controllers: _formControllers,
                          state: state,
                          controller: controller,
                          rolesAsync: rolesAsync,
                          successFloatAnimation: _successFloatAnimation,
                          isStartingKyc: _isStartingKyc,
                          step1AutovalidateMode: _step1Attempted
                              ? AutovalidateMode.onUserInteraction
                              : AutovalidateMode.disabled,
                          step2AutovalidateMode: _step2Attempted
                              ? AutovalidateMode.onUserInteraction
                              : AutovalidateMode.disabled,
                          onSelectDate: () =>
                              _formControllers.selectDateOfBirth(context, controller),
                          onContinue: () => _flow.continueStep(context),
                          onBack: () => _flow.goBack(context),
                          onRoleSelected: _flow.onRoleSelected,
                          onRetryRoles: () => ref.invalidate(authRolesProvider),
                          onVerifyReferral: _flow.verifyReferral,
                          onUseCurrentLocation: () =>
                              _flow.detectCurrentLocation(context),
                          onPickLocation: (lat, lng) =>
                              _flow.pickMapLocation(context, lat, lng),
                          onSearchLocation: (query) =>
                              _flow.searchLocation(context, query),
                          onConfirmLocation: () =>
                              _flow.confirmMapLocation(context),
                          onCompleteKyc: () => _flow.handleCompleteKyc(context),
                          onExploreBooks: () =>
                              _flow.handleExploreBooks(context),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}
