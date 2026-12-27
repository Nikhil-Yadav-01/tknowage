import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/navigation/route_guards.dart';
import '../../../../core/storage/auth_flow_stage.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../../core/utils/app_validators.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../data/repositories/auth_repository_provider.dart';
import '../../domain/models/auth_role.dart';
import '../../domain/models/otp_verification_state.dart';
import '../providers/auth_session_provider.dart';
import '../providers/signup_controller.dart';
import 'signup_dialogs.dart';
import 'signup_form_controllers.dart';

/// Coordinates multi-step navigation, GPS prompts, registration submission,
/// and post-signup KYC/OTP handoff for [SignupScreen].
class SignupFlowCoordinator {
  static const Duration _pageAnimDuration = Duration(milliseconds: 450);

  final WidgetRef ref;
  final SignupFormControllers controllers;
  final PageController pageController;
  final int totalSteps;
  final ValueChanged<bool> setStartingKyc;
  final bool Function() isStartingKyc;
  final VoidCallback? onLogin;
  final VoidCallback? onCompleteKyc;
  final VoidCallback? onExploreBooks;
  final ValueChanged<int>? onStepValidationAttempted;

  const SignupFlowCoordinator({
    required this.ref,
    required this.controllers,
    required this.pageController,
    required this.totalSteps,
    required this.setStartingKyc,
    required this.isStartingKyc,
    this.onLogin,
    this.onCompleteKyc,
    this.onExploreBooks,
    this.onStepValidationAttempted,
  });

  String _formatError(Object e) =>
      e is AppFailure ? e.message : e.toString().replaceFirst('Exception: ', '');

  Future<void> jumpToStep(int step) async {
    ref.read(signupControllerProvider.notifier).goToStep(step);
    await pageController.animateToPage(
      (step - 1).clamp(0, totalSteps - 1),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  Future<void> continueStep(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final controller = ref.read(signupControllerProvider.notifier);
    final state = ref.read(signupControllerProvider);

    if (state.currentStep == 1) {
      onStepValidationAttempted?.call(1);
      if (!controllers.validateStep1()) return;
      controllers.syncStep1(controller);
    } else if (state.currentStep == 2) {
      onStepValidationAttempted?.call(2);
      if (!controllers.validateStep2()) return;
      controllers.syncStep2(controller);
      final updated = ref.read(signupControllerProvider);
      final rolesAsync = ref.read(authRolesProvider);
      if (rolesAsync.hasError ||
          (!rolesAsync.isLoading && (rolesAsync.valueOrNull?.isEmpty ?? true))) {
        context.showErrorSnackBar(
          'Unable to verify user roles from server. Tap Retry first.',
        );
        return;
      }
      final loadedRoles = rolesAsync.valueOrNull;
      final roleMatches = loadedRoles == null ||
          loadedRoles.any((r) => r.id == updated.roleId);
      if (!roleMatches ||
          (updated.roleId == null && updated.userType.trim().isEmpty)) {
        context.showErrorSnackBar('Please select a user role to continue.');
        return;
      }
      final referral = updated.referralCode.trim();
      if (referral.isNotEmpty) {
        final refErr = AppValidators.referralCode(referral);
        if (refErr != null) {
          context.showErrorSnackBar(refErr);
          return;
        }
        if (updated.isReferralValid == false) {
          context.showErrorSnackBar(
            updated.referralMessage ??
                'Referral code is invalid. Clear it or enter a valid code.',
          );
          return;
        }
        if (updated.isReferralValid == null) {
          final isValid = await controller.verifyReferralCode();
          if (!context.mounted) return;
          if (!isValid) {
            final latest = ref.read(signupControllerProvider);
            context.showErrorSnackBar(
              latest.referralMessage ??
                  'Referral code is invalid. Clear it or enter a valid code.',
            );
            return;
          }
        }
      }
    } else if (state.currentStep == 4) {
      await confirmMapLocation(context);
      return;
    }

    if (state.isLastStep) return;
    controller.nextStep();
    await pageController.nextPage(
      duration: _pageAnimDuration,
      curve: Curves.easeInOut,
    );
  }

  Future<void> goBack(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final state = ref.read(signupControllerProvider);
    if (state.currentStep == 1) {
      onLogin != null ? onLogin!() : AppNavigator.maybePop(context);
      return;
    }
    if (state.currentStep == 2) {
      controllers.syncStep2(ref.read(signupControllerProvider.notifier));
    }
    ref.read(signupControllerProvider.notifier).previousStep();
    await pageController.previousPage(
      duration: _pageAnimDuration,
      curve: Curves.easeInOut,
    );
  }

  Future<void> detectCurrentLocation(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final controller = ref.read(signupControllerProvider.notifier);
    final result = await controller.detectCurrentLocation();
    if (!context.mounted) return;

    if (result.isSuccess && result.hasCoordinates) {
      controllers.applyLocationResult(result);
      if (result.missingFields.isNotEmpty) {
        context.showWarningSnackBar(
          result.message ??
              'Location detected, missing: ${result.missingFields.join(', ')}.',
        );
      } else {
        context.showSuccessSnackBar(
          'Real location detected: ${result.city}, ${result.stateName}',
        );
      }
      return;
    }

    final needsPrompt = result.status == LocationFetchStatus.serviceDisabled ||
        result.status == LocationFetchStatus.permissionDenied ||
        result.status == LocationFetchStatus.permissionDeniedForever;
    if (needsPrompt) {
      await showSignupEnableLocationDialog(
        context,
        result: result,
        controller: controller,
        onRetry: () => detectCurrentLocation(context),
      );
    } else {
      context.showErrorSnackBar(
        result.message ??
            'Could not detect real GPS coordinates. Please check GPS signal.',
      );
    }
  }

  Future<void> pickMapLocation(
    BuildContext context,
    double latitude,
    double longitude,
  ) async {
    final controller = ref.read(signupControllerProvider.notifier);
    final result = await controller.pickMapCoordinates(latitude, longitude);
    if (!context.mounted || result == null) return;
    controllers.applyLocationResult(result);
  }

  Future<void> searchLocation(BuildContext context, String query) async {
    FocusScope.of(context).unfocus();
    final controller = ref.read(signupControllerProvider.notifier);
    final result = await controller.searchMapLocation(query);
    if (!context.mounted) return;
    if (result.isSuccess && result.hasCoordinates) {
      controllers.applyLocationResult(result);
      return;
    }
    if (result.message != null && result.message!.isNotEmpty) {
      context.showErrorSnackBar(result.message!);
    }
  }

  Future<void> confirmMapLocation(BuildContext context) async {
    if (!ref.read(signupControllerProvider).hasCoordinates) {
      final proceed = await showSignupConfirmWithoutGpsDialog(
        context,
        onEnableLocation: () => detectCurrentLocation(context),
      );
      if (proceed != true || !context.mounted) return;
    }
    await submitRegistration(context);
  }

  Future<void> _redirectToError(
    BuildContext context, {
    required String message,
    Map<String, String> fieldErrors = const {},
    bool runClientValidation = false,
    String? missingFieldLabel,
  }) async {
    context.showErrorSnackBar(message);
    final int? targetStep = missingFieldLabel != null
        ? controllers.stepForMissingField(missingFieldLabel)
        : (controllers.stepForFieldErrors(fieldErrors) ??
            controllers.stepForErrorMessage(message));
    if (targetStep == null) return;

    await jumpToStep(targetStep);
    if (!context.mounted) return;
    if (runClientValidation) {
      onStepValidationAttempted?.call(targetStep);
      if (targetStep == 1) controllers.validateStep1();
      if (targetStep == 2) controllers.validateStep2();
    }
    final focusNode = controllers.focusNodeForError(
      fieldErrors: fieldErrors,
      message: missingFieldLabel ?? message,
    );
    await controllers.scrollAndFocus(focusNode);
  }

  Future<void> submitRegistration(BuildContext context) async {
    final controller = ref.read(signupControllerProvider.notifier);
    final missing = ref.read(signupControllerProvider).missingRegistrationFields;
    if (missing.isNotEmpty) {
      await _redirectToError(
        context,
        message: 'Missing required details: ${missing.join(', ')}',
        runClientValidation: true,
        missingFieldLabel: missing.first,
      );
      return;
    }

    RouteGuards.allowAuthenticatedSignupCompletion = true;
    try {
      await controller.submitRegistration();
      await LocalStorage.setPendingSignupWelcome(true);
      if (!context.mounted) return;
      await pageController.animateToPage(
        4,
        duration: _pageAnimDuration,
        curve: Curves.easeInOut,
      );
    } on ValidationFailure catch (e) {
      RouteGuards.allowAuthenticatedSignupCompletion = false;
      if (!context.mounted) return;
      final latestErrors = ref.read(signupControllerProvider).fieldErrors;
      await _redirectToError(
        context,
        message: e.message,
        fieldErrors: latestErrors,
      );
    } catch (e) {
      RouteGuards.allowAuthenticatedSignupCompletion = false;
      if (!context.mounted) return;
      final latestErrors = ref.read(signupControllerProvider).fieldErrors;
      await _redirectToError(
        context,
        message: _formatError(e),
        fieldErrors: latestErrors,
      );
    }
  }

  Future<void> verifyReferral() async {
    final controller = ref.read(signupControllerProvider.notifier);
    controller.updateReferralCode(controllers.referralCode.text.trim());
    await controller.verifyReferralCode();
  }

  void onRoleSelected(AuthRole role) {
    controllers.userType.text = role.name;
    ref.read(signupControllerProvider.notifier).updateRole(role);
  }

  Future<void> handleCompleteKyc(BuildContext context) async {
    if (onCompleteKyc != null) {
      RouteGuards.allowAuthenticatedSignupCompletion = false;
      await LocalStorage.setPendingSignupWelcome(false);
      onCompleteKyc!();
      return;
    }
    if (isStartingKyc()) return;

    final sessionUser = ref.read(authSessionProvider).user;
    final signupState = ref.read(signupControllerProvider);
    var cleanMobile = AppValidators.normalizeMobile10Digits(
      (sessionUser?.phoneNumber.isNotEmpty ?? false)
          ? sessionUser!.phoneNumber
          : signupState.normalizedMobile,
    );

    if (AppValidators.indianMobile(cleanMobile) != null) {
      final entered = await showSignupMissingMobileDialog(context);
      if (!context.mounted || entered == null) return;
      cleanMobile = entered;
      await _persistUpdatedMobile(entered);
    }

    setStartingKyc(true);
    try {
      await ref.read(authRepositoryProvider).sendOtp(phoneNumber: cleanMobile);
      RouteGuards.allowAuthenticatedSignupCompletion = false;
      RouteGuards.skipNextAutoSendOtp = true;
      await LocalStorage.setPendingSignupWelcome(false);
      await ref
          .read(authSessionProvider.notifier)
          .advanceFlowStage(AuthFlowStage.authenticated);
      if (!context.mounted) return;
      context.showSuccessSnackBar(
        'Verification code sent to ${AppValidators.maskMobileForDisplay(cleanMobile)}',
      );
      AppNavigator.toOtpVerification(
        context,
        query: OtpVerificationQuery(
          identifier: cleanMobile,
          displayTarget: AppValidators.maskMobileForDisplay(cleanMobile),
          flow: OtpVerificationFlow.postSignupKyc,
          allowEditIdentifier: true,
        ),
      );
    } catch (e) {
      RouteGuards.skipNextAutoSendOtp = false;
      if (context.mounted) context.showErrorSnackBar(_formatError(e));
    } finally {
      if (context.mounted) setStartingKyc(false);
    }
  }

  Future<void> _persistUpdatedMobile(String mobile) async {
    final user = ref.read(authSessionProvider).user;
    if (user == null) return;
    try {
      final updated = await ref
          .read(authRepositoryProvider)
          .updateMobileNumber(currentUser: user, newMobile10Digits: mobile);
      await ref.read(authSessionProvider.notifier).updateUser(updated);
    } catch (_) {}
  }

  Future<void> handleExploreBooks(BuildContext context) async {
    RouteGuards.allowAuthenticatedSignupCompletion = false;
    await LocalStorage.setPendingSignupWelcome(false);
    if (onExploreBooks != null) {
      onExploreBooks!();
      return;
    }
    await ref.read(authSessionProvider.notifier).logout();
    if (context.mounted) AppNavigator.toLogin(context, clearStack: true);
  }
}
