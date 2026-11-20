import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/wallet_repository_provider.dart';
import '../../domain/models/payment_verification_data.dart';
import '../../domain/repositories/wallet_repository.dart';

export '../../domain/models/payment_verification_data.dart';

/// Riverpod controller managing payment verification, UPI validation, and payout preference.
class PaymentVerificationController extends AutoDisposeFamilyAsyncNotifier<
    PaymentVerificationData, PaymentVerificationQuery> {
  WalletRepository get _repository => ref.read(walletRepositoryProvider);

  @override
  FutureOr<PaymentVerificationData> build(PaymentVerificationQuery arg) {
    return _repository.getPaymentVerificationData(arg);
  }

  /// Updates the UPI ID text and resets validation if value changed.
  void setUpiId(String value) {
    final current = state.valueOrNull;
    if (current == null) return;

    final trimmed = value.trim();
    final changed = current.upiId != trimmed;

    state = AsyncData(
      current.copyWith(
        upiId: trimmed,
        isUpiVerified: changed ? false : current.isUpiVerified,
        clearStatusMessage: true,
        clearErrorMessage: true,
      ),
    );
  }

  /// Sets whether the user prefers UPI over direct bank transfer.
  void setPreferUpi(bool value) {
    final current = state.valueOrNull;
    if (current == null) return;

    state = AsyncData(
      current.copyWith(
        preferUpi: value,
        clearErrorMessage: true,
      ),
    );
  }

  /// Verifies the entered UPI ID with the repository/gateway.
  Future<bool> verifyUpi() async {
    final current = state.valueOrNull;
    if (current == null) return false;

    if (current.upiId.isEmpty) {
      state = AsyncData(
        current.copyWith(
          errorMessage: 'Enter a valid UPI ID (e.g. username@bank)',
          clearStatusMessage: true,
        ),
      );
      return false;
    }

    try {
      final isValid = await _repository.verifyUpiId(current.upiId);
      if (isValid) {
        state = AsyncData(
          current.copyWith(
            isUpiVerified: true,
            statusMessage:
                'UPI ID format valid. Real verification requires a payout API.',
            clearErrorMessage: true,
          ),
        );
        return true;
      }
      return false;
    } catch (e) {
      state = AsyncData(
        current.copyWith(
          isUpiVerified: false,
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
          clearStatusMessage: true,
        ),
      );
      return false;
    }
  }

  /// Confirms and commits the payment verification details.
  Future<bool> confirmVerification() async {
    final current = state.valueOrNull;
    if (current == null) return false;

    if (current.preferUpi && !current.isUpiVerified) {
      state = AsyncData(
        current.copyWith(
          errorMessage: 'Please validate your UPI ID first.',
        ),
      );
      return false;
    }

    state = AsyncData(
      current.copyWith(
        isSubmitting: true,
        clearErrorMessage: true,
      ),
    );

    try {
      await _repository.confirmPaymentVerification(
        bankName: current.bankName,
        accountLast4: current.accountLast4,
        accountHolder: current.accountHolder,
        accountType: current.accountType,
        ifsc: current.ifsc,
        upiId: current.isUpiVerified ? current.upiId : null,
        preferUpi: current.preferUpi && current.isUpiVerified,
      );

      final updated = state.valueOrNull;
      if (updated != null) {
        state = AsyncData(updated.copyWith(isSubmitting: false));
      }
      return true;
    } catch (e) {
      final updated = state.valueOrNull;
      if (updated != null) {
        state = AsyncData(
          updated.copyWith(
            isSubmitting: false,
            errorMessage: e.toString().replaceFirst('Exception: ', ''),
          ),
        );
      }
      return false;
    }
  }

  /// Reloads the verification data from repository.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      return _repository.getPaymentVerificationData(arg);
    });
  }
}

/// Provider exposing [PaymentVerificationController] family.
final paymentVerificationControllerProvider =
    AutoDisposeAsyncNotifierProviderFamily<
        PaymentVerificationController,
        PaymentVerificationData,
        PaymentVerificationQuery>(
  PaymentVerificationController.new,
);
