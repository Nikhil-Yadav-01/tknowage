import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/token_storage.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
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

  bool get hasPanDetails =>
      panNumber.trim().length == 10 &&
      panImagePath != null &&
      panImagePath!.trim().isNotEmpty;

  bool get hasBankDetails =>
      bankName.trim().isNotEmpty &&
      ifscCode.trim().isNotEmpty &&
      accountNumber.trim().isNotEmpty &&
      accountHolderName.trim().isNotEmpty;

  List<String> get missingMandatoryAadhaarItems {
    final missing = <String>[];
    if (aadhaarNumber.trim().length != 12) missing.add('12-digit Aadhaar Number');
    if (aadhaarFrontImagePath == null || aadhaarFrontImagePath!.isEmpty) {
      missing.add('Aadhaar Front Image');
    }
    if (aadhaarBackImagePath == null || aadhaarBackImagePath!.isEmpty) {
      missing.add('Aadhaar Back Image');
    }
    return missing;
  }

  List<String> missingItemsForSubmission({
    String? fallbackFullName,
    bool includeBankDetails = true,
  }) {
    final missing = <String>[...missingMandatoryAadhaarItems];
    final resolvedName = _resolveFullName(fallbackFullName);
    if (resolvedName.isEmpty) {
      missing.add('Full Name');
    }

    final hasAnyPan = panNumber.trim().isNotEmpty ||
        (panImagePath != null && panImagePath!.trim().isNotEmpty);
    if (hasAnyPan) {
      if (panNumber.trim().length != 10) missing.add('10-character PAN Number');
      if (panImagePath == null || panImagePath!.isEmpty) {
        missing.add('PAN Card Image');
      }
    }

    if (includeBankDetails) {
      if (bankName.trim().isEmpty) missing.add('Bank Name');
      if (ifscCode.trim().isEmpty) missing.add('IFSC Code');
      if (accountNumber.trim().isEmpty) missing.add('Account Number');
      if (accountHolderName.trim().isEmpty) missing.add('Account Holder Name');
    }
    return missing;
  }

  List<String> get missingDocumentsAndFields => missingItemsForSubmission();

  String _resolveFullName(String? fallbackFullName) {
    if (fullName.trim().isNotEmpty) return fullName.trim();
    if (accountHolderName.trim().isNotEmpty) return accountHolderName.trim();
    return (fallbackFullName ?? '').trim();
  }

  KycSubmissionDto toDto({
    String? fallbackFullName,
    bool includePanDetails = true,
    bool includeBankDetails = true,
  }) {
    return KycSubmissionDto(
      fullName: _resolveFullName(fallbackFullName),
      aadhaarNumber: aadhaarNumber.trim(),
      panNumber: includePanDetails ? panNumber.trim().toUpperCase() : '',
      bankName: includeBankDetails ? bankName.trim() : '',
      ifscCode: includeBankDetails ? ifscCode.trim().toUpperCase() : '',
      accountNumber: includeBankDetails ? accountNumber.trim() : '',
      accountHolderName: includeBankDetails ? accountHolderName.trim() : '',
      aadhaarFrontImagePath: aadhaarFrontImagePath ?? '',
      aadhaarBackImagePath: aadhaarBackImagePath ?? '',
      panImagePath: includePanDetails ? (panImagePath ?? '') : '',
    );
  }

  KycSubmissionDraft copyWith({
    String? fullName,
    String? aadhaarNumber,
    String? aadhaarFrontImagePath,
    String? aadhaarBackImagePath,
    String? panNumber,
    String? panImagePath,
    bool clearPanImagePath = false,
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
      panImagePath:
          clearPanImagePath ? null : (panImagePath ?? this.panImagePath),
      bankName: bankName ?? this.bankName,
      ifscCode: ifscCode ?? this.ifscCode,
      accountNumber: accountNumber ?? this.accountNumber,
      accountHolderName: accountHolderName ?? this.accountHolderName,
    );
  }

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'aadhaarNumber': aadhaarNumber,
        'aadhaarFrontImagePath': aadhaarFrontImagePath,
        'aadhaarBackImagePath': aadhaarBackImagePath,
        'panNumber': panNumber,
        'panImagePath': panImagePath,
        'bankName': bankName,
        'ifscCode': ifscCode,
        'accountNumber': accountNumber,
        'accountHolderName': accountHolderName,
      };

  factory KycSubmissionDraft.fromJson(Map<String, dynamic> json) {
    return KycSubmissionDraft(
      fullName: json['fullName'] as String? ?? '',
      aadhaarNumber: json['aadhaarNumber'] as String? ?? '',
      aadhaarFrontImagePath: json['aadhaarFrontImagePath'] as String?,
      aadhaarBackImagePath: json['aadhaarBackImagePath'] as String?,
      panNumber: json['panNumber'] as String? ?? '',
      panImagePath: json['panImagePath'] as String?,
      bankName: json['bankName'] as String? ?? '',
      ifscCode: json['ifscCode'] as String? ?? '',
      accountNumber: json['accountNumber'] as String? ?? '',
      accountHolderName: json['accountHolderName'] as String? ?? '',
    );
  }
}

class KycSubmissionDraftController extends Notifier<KycSubmissionDraft> {
  @override
  KycSubmissionDraft build() {
    ref.listen(authSessionProvider, (prev, next) {
      final prevId = prev?.user?.id;
      final nextId = next.user?.id;
      if (!next.isAuthenticated || (prevId != null && prevId != nextId)) {
        state = const KycSubmissionDraft();
      }
    });

    final user = ref.read(authSessionProvider).user;
    if (user != null) {
      final saved = ref.read(tokenStorageProvider).getKycDraftForUser(user);
      if (saved != null) {
        return KycSubmissionDraft.fromJson(saved);
      }
    }
    return const KycSubmissionDraft();
  }

  void _persistDraft() {
    final user = ref.read(authSessionProvider).user;
    if (user == null) return;
    ref.read(tokenStorageProvider).saveKycDraftForUser(user, state.toJson());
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
    _persistDraft();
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
    _persistDraft();
  }

  void clearPanDetails({String? fallbackFullName}) {
    state = state.copyWith(
      fullName: state.fullName.trim().isNotEmpty
          ? state.fullName
          : (fallbackFullName ?? ''),
      panNumber: '',
      clearPanImagePath: true,
    );
    _persistDraft();
  }

  void clearBankDetails() {
    state = state.copyWith(
      bankName: '',
      ifscCode: '',
      accountNumber: '',
      accountHolderName: '',
    );
    _persistDraft();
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
    _persistDraft();
  }

  void reset() {
    state = const KycSubmissionDraft();
    ref.read(tokenStorageProvider).clearKycDraft();
  }
}

final kycSubmissionDraftProvider =
    NotifierProvider<KycSubmissionDraftController, KycSubmissionDraft>(
  KycSubmissionDraftController.new,
);
