import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../data/repositories/auth_repository_provider.dart';
import '../../domain/models/otp_verification_state.dart';
import 'auth_session_provider.dart';

/// Controller managing OTP entry, countdown timer, resend, and verification.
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

  /// Resends OTP to the registered phone number.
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

  /// Submits the current OTP for verification.
  Future<bool> verifyOtp() async {
    if (!state.isComplete || state.isVerifying) return false;

    state = state.copyWith(isVerifying: true, errorMessage: null);

    try {
      final repo = ref.read(authRepositoryProvider);
      final user = await repo.verifyOtp(
        phoneNumber: arg,
        otp: state.otp,
      );

      _timer?.cancel();
      state = state.copyWith(
        isVerifying: false,
        isSuccess: true,
      );
      await ref.read(authSessionProvider.notifier).signIn(user);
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

/// Provider family for OtpVerificationController parameterized by masked phone number.
final otpVerificationControllerProvider = AutoDisposeNotifierProviderFamily<
    OtpVerificationController, OtpVerificationState, String>(
  OtpVerificationController.new,
);
