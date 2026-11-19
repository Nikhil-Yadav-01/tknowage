import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/wallet_repository_provider.dart';
import '../../domain/models/bank_account_details.dart';
import '../../domain/repositories/wallet_repository.dart';

export '../../domain/models/bank_account_details.dart';

/// Form state for [BankDetailsScreen].
class BankDetailsFormState {
  final String accountHolder;
  final String ifsc;
  final String accountNumber;
  final String confirmAccountNumber;
  final String accountType;
  final bool obscure;
  final bool isSubmitting;
  final String? inferredBankName;
  final String? errorMessage;

  const BankDetailsFormState({
    this.accountHolder = '',
    this.ifsc = '',
    this.accountNumber = '',
    this.confirmAccountNumber = '',
    this.accountType = 'Savings',
    this.obscure = true,
    this.isSubmitting = false,
    this.inferredBankName,
    this.errorMessage,
  });

  bool get isAccountNumberMatching =>
      accountNumber.isNotEmpty && accountNumber == confirmAccountNumber;

  BankDetailsFormState copyWith({
    String? accountHolder,
    String? ifsc,
    String? accountNumber,
    String? confirmAccountNumber,
    String? accountType,
    bool? obscure,
    bool? isSubmitting,
    String? inferredBankName,
    String? errorMessage,
    bool clearError = false,
  }) {
    return BankDetailsFormState(
      accountHolder: accountHolder ?? this.accountHolder,
      ifsc: ifsc ?? this.ifsc,
      accountNumber: accountNumber ?? this.accountNumber,
      confirmAccountNumber:
          confirmAccountNumber ?? this.confirmAccountNumber,
      accountType: accountType ?? this.accountType,
      obscure: obscure ?? this.obscure,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      inferredBankName: inferredBankName ?? this.inferredBankName,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Riverpod controller managing bank account input, validation, and submission.
class BankDetailsController extends AutoDisposeNotifier<BankDetailsFormState> {
  WalletRepository get _repository => ref.read(walletRepositoryProvider);

  @override
  BankDetailsFormState build() {
    return const BankDetailsFormState();
  }

  void setAccountHolder(String value) {
    state = state.copyWith(accountHolder: value, clearError: true);
  }

  Future<void> setIfsc(String value) async {
    final cleanIfsc = value.trim().toUpperCase();
    state = state.copyWith(ifsc: cleanIfsc, clearError: true);
    if (cleanIfsc.length >= 4) {
      final bank = await _repository.lookupBankNameByIfsc(cleanIfsc);
      state = state.copyWith(inferredBankName: bank);
    }
  }

  void setAccountNumber(String value) {
    state = state.copyWith(accountNumber: value, clearError: true);
  }

  void setConfirmAccountNumber(String value) {
    state = state.copyWith(confirmAccountNumber: value, clearError: true);
  }

  void setAccountType(String value) {
    state = state.copyWith(accountType: value, clearError: true);
  }

  void toggleObscure() {
    state = state.copyWith(obscure: !state.obscure);
  }

  /// Validates and submits the bank account details to the backend/gateway.
  Future<BankAccountDetails?> submit() async {
    final account = state.accountNumber.trim();
    final confirm = state.confirmAccountNumber.trim();

    if (account != confirm) {
      state = state.copyWith(errorMessage: 'Account numbers do not match');
      return null;
    }

    state = state.copyWith(isSubmitting: true, clearError: true);

    try {
      final bankDetails = BankAccountDetails(
        accountHolder: state.accountHolder.trim(),
        ifsc: state.ifsc.trim().toUpperCase(),
        accountNumber: account,
        accountType: state.accountType,
        bankName: state.inferredBankName ?? 'Bank account',
      );

      final verified =
          await _repository.validateAndSaveBankDetails(bankDetails);
      state = state.copyWith(isSubmitting: false);
      return verified;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: e.toString(),
      );
      return null;
    }
  }
}

/// Provider exposing [BankDetailsController].
final bankDetailsControllerProvider =
    AutoDisposeNotifierProvider<BankDetailsController, BankDetailsFormState>(
  BankDetailsController.new,
);
