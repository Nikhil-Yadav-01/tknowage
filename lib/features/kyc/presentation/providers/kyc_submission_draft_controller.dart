import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/dto/kyc_dtos.dart';

/// Shared draft collecting multi-step KYC documents & payout details cleanly
/// before submitting to live `POST /api/KYC/kyc/submit`.
class KycSubmissionDraft {
  final String fullName;
  final String aadhaarNumber;
  final String? aadhaarFrontImagePath;
  final String? aadhaarBackImagePath;
  final String panNumber;
  final String? panImagePath;
  final String bankName;
  final String ifscCode;
  final String accountNumber;
  final String accountHolderName;

  const KycSubmissionDraft({
    this.fullName = '',
    this.aadhaarNumber = '',
    this.aadhaarFrontImagePath,
    this.aadhaarBackImagePath,
    this.panNumber = '',
    this.panImagePath,
    this.bankName = '',
    this.ifscCode = '',
    this.accountNumber = '',
    this.accountHolderName = '',
  });

  List<String> get missingDocumentsAndFields {
    final missing = <String>[];
    if (fullName.trim().isEmpty) missing.add('Full Name');
    if (aadhaarNumber.trim().length != 12) missing.add('12-digit Aadhaar Number');
    if (aadhaarFrontImagePath == null || aadhaarFrontImagePath!.isEmpty) {
      missing.add('Aadhaar Front Image');
    }
    if (aadhaarBackImagePath == null || aadhaarBackImagePath!.isEmpty) {
      missing.add('Aadhaar Back Image');
    }
    if (panNumber.trim().length != 10) missing.add('10-character PAN Number');
    if (panImagePath == null || panImagePath!.isEmpty) {
      missing.add('PAN Card Image');
    }
    if (bankName.trim().isEmpty) missing.add('Bank Name');
    if (ifscCode.trim().isEmpty) missing.add('IFSC Code');
    if (accountNumber.trim().isEmpty) missing.add('Account Number');
    if (accountHolderName.trim().isEmpty) missing.add('Account Holder Name');
    return missing;
  }

  KycSubmissionDto toDto() {
    return KycSubmissionDto(
      fullName: fullName.trim(),
      aadhaarNumber: aadhaarNumber.trim(),
      panNumber: panNumber.trim().toUpperCase(),
      bankName: bankName.trim(),
      ifscCode: ifscCode.trim().toUpperCase(),
      accountNumber: accountNumber.trim(),
      accountHolderName: accountHolderName.trim(),
      aadhaarFrontImagePath: aadhaarFrontImagePath ?? '',
      aadhaarBackImagePath: aadhaarBackImagePath ?? '',
      panImagePath: panImagePath ?? '',
    );
  }

  KycSubmissionDraft copyWith({
    String? fullName,
    String? aadhaarNumber,
    String? aadhaarFrontImagePath,
    String? aadhaarBackImagePath,
    String? panNumber,
    String? panImagePath,
    String? bankName,
    String? ifscCode,
    String? accountNumber,
    String? accountHolderName,
  }) {
    return KycSubmissionDraft(
      fullName: fullName ?? this.fullName,
      aadhaarNumber: aadhaarNumber ?? this.aadhaarNumber,
      aadhaarFrontImagePath:
          aadhaarFrontImagePath ?? this.aadhaarFrontImagePath,
      aadhaarBackImagePath: aadhaarBackImagePath ?? this.aadhaarBackImagePath,
      panNumber: panNumber ?? this.panNumber,
      panImagePath: panImagePath ?? this.panImagePath,
      bankName: bankName ?? this.bankName,
      ifscCode: ifscCode ?? this.ifscCode,
      accountNumber: accountNumber ?? this.accountNumber,
      accountHolderName: accountHolderName ?? this.accountHolderName,
    );
  }
}

class KycSubmissionDraftController extends Notifier<KycSubmissionDraft> {
  @override
  KycSubmissionDraft build() {
    return const KycSubmissionDraft();
  }

  void setAadhaarDetails({
    required String aadhaarNumber,
    required String frontImagePath,
    required String backImagePath,
  }) {
    state = state.copyWith(
      aadhaarNumber: aadhaarNumber,
      aadhaarFrontImagePath: frontImagePath,
      aadhaarBackImagePath: backImagePath,
    );
  }

  void setPanDetails({
    required String fullName,
    required String panNumber,
    required String panImagePath,
  }) {
    state = state.copyWith(
      fullName: fullName,
      panNumber: panNumber,
      panImagePath: panImagePath,
    );
  }

  void setBankDetails({
    required String bankName,
    required String ifscCode,
    required String accountNumber,
    required String accountHolderName,
  }) {
    state = state.copyWith(
      bankName: bankName,
      ifscCode: ifscCode,
      accountNumber: accountNumber,
      accountHolderName: accountHolderName,
    );
  }

  void reset() {
    state = const KycSubmissionDraft();
  }
}

final kycSubmissionDraftProvider =
    NotifierProvider<KycSubmissionDraftController, KycSubmissionDraft>(
  KycSubmissionDraftController.new,
);
