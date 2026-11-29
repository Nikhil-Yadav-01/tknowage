import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/storage/auth_flow_stage.dart';
import '../../../../core/utils/app_validators.dart';
import '../../data/repositories/auth_repository_provider.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/models/otp_verification_state.dart';
import 'auth_session_provider.dart';

/// Controller managing OTP entry, countdown timer, resend, mobile update,
/// and live verification via `/send/otp` and `/verify/otp`.
class OtpVerificationController
    extends AutoDisposeFamilyNotifier<OtpVerificationState, String> {
  Timer? _timer;

  @override
  OtpVerificationState build(String arg) {
    ref.onDispose(() {
      _timer?.cancel();
    });

    _startCountdown();
    return const OtpVerificationState();
  }

  void _startCountdown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.secondsRemaining <= 1) {
        timer.cancel();
        state = state.copyWith(secondsRemaining: 0);
      } else {
        state = state.copyWith(secondsRemaining: state.secondsRemaining - 1);
      }
    });
  }

  /// Manually update seconds remaining (used in testing or resets).
  void setSecondsRemaining(int seconds) {
    state = state.copyWith(secondsRemaining: seconds);
    if (seconds <= 0) {
      _timer?.cancel();
    }
  }

  /// Updates the full OTP string.
  void updateOtp(String otp) {
    state = state.copyWith(otp: otp, errorMessage: null);
  }

  /// Updates a single digit at [index].
  void updateDigit(int index, String digit) {
    if (index < 0 || index >= 6) return;
    final chars = state.otp.padRight(6, ' ').split('');
    chars[index] = digit.isEmpty ? ' ' : digit[0];
    final newOtp = chars.join('').trimRight();
    state = state.copyWith(otp: newOtp, errorMessage: null);
  }

  /// Resends OTP to [arg] (the raw 10-digit mobile or email).
  Future<void> resendOtp() async {
    if (!state.canResend) return;

    state = state.copyWith(isResending: true, errorMessage: null);

    try {
      final repo = ref.read(authRepositoryProvider);
      await repo.sendOtp(phoneNumber: arg);
      state = state.copyWith(
        isResending: false,
        secondsRemaining: 45,
        otp: '',
      );
      _startCountdown();
    } catch (e) {
      final msg = e is AppFailure ? e.message : e.toString();
      state = state.copyWith(
        isResending: false,
        errorMessage: msg,
      );
      rethrow;
    }
  }

  /// Updates the registered user's 10-digit mobile number on backend profile
  /// and sends a fresh OTP to the corrected number.
  Future<AuthUser?> updateMobileAndResend(
    String newMobile, {
    String? nameOverride,
    String? emailOverride,
  }) async {
    final cleanMobile = AppValidators.normalizeMobile10Digits(newMobile);
    final mobileErr = AppValidators.indianMobile(cleanMobile);
    if (mobileErr != null) {
      throw ValidationFailure(mobileErr);
    }

    state = state.copyWith(isUpdatingMobile: true, errorMessage: null);
    try {
      final repo = ref.read(authRepositoryProvider);
      final currentSession = ref.read(authSessionProvider);
      AuthUser? updatedUser;

      if (currentSession.isAuthenticated && currentSession.user != null) {
        final effectiveUser = currentSession.user!.copyWith(
          name: (nameOverride != null && nameOverride.trim().isNotEmpty)
              ? nameOverride.trim()
              : currentSession.user!.name,
          email: (emailOverride != null && emailOverride.trim().isNotEmpty)
              ? emailOverride.trim()
              : currentSession.user!.email,
        );
        updatedUser = await repo.updateMobileNumber(
          currentUser: effectiveUser,
          newMobile10Digits: cleanMobile,
        );
        await ref.read(authSessionProvider.notifier).updateUser(
              updatedUser,
              stage: AuthFlowStage.authenticated,
            );
      }

      await repo.sendOtp(phoneNumber: cleanMobile);
      state = state.copyWith(
        isUpdatingMobile: false,
        secondsRemaining: 45,
        otp: '',
      );
      return updatedUser;
    } catch (e) {
      final msg = e is AppFailure ? e.message : e.toString();
      state = state.copyWith(
        isUpdatingMobile: false,
        errorMessage: msg,
      );
      rethrow;
    }
  }

  /// Submits the current 6-digit OTP for verification.
  Future<bool> verifyOtp() async {
    if (!state.isComplete || state.isVerifying) return false;

    state = state.copyWith(isVerifying: true, errorMessage: null);

    try {
      final repo = ref.read(authRepositoryProvider);
      final verifiedResult = await repo.verifyOtp(
        phoneNumber: arg,
        otp: state.otp,
      );

      _timer?.cancel();
      state = state.copyWith(
        isVerifying: false,
        isSuccess: true,
      );

      // Preserve existing authenticated session JWT while advancing stage to
      // phoneOtpVerified; if backend returned a full user + JWT directly, sign in cleanly.
      final session = ref.read(authSessionProvider);
      if (verifiedResult.token != null && verifiedResult.token!.isNotEmpty) {
        await ref.read(authSessionProvider.notifier).signIn(
              verifiedResult,
              initialStage: AuthFlowStage.phoneOtpVerified,
            );
      } else if (session.isAuthenticated && session.user != null) {
        await ref.read(authSessionProvider.notifier).advanceFlowStage(
              AuthFlowStage.phoneOtpVerified,
              updatedUser: session.user!.copyWith(isPhoneVerified: true),
            );
      }

      return true;
    } catch (e) {
      final msg = e is AppFailure ? e.message : e.toString();
      state = state.copyWith(
        isVerifying: false,
        errorMessage: msg,
      );
      rethrow;
    }
  }
}

/// Provider family for OtpVerificationController parameterized by raw phone/email identifier.
final otpVerificationControllerProvider = AutoDisposeNotifierProviderFamily<
    OtpVerificationController, OtpVerificationState, String>(
  OtpVerificationController.new,
);
