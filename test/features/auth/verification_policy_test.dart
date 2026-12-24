import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/storage/auth_flow_stage.dart';
import 'package:tknowage/features/auth/data/dto/auth_dtos.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/auth/domain/models/verification_progress.dart';
import 'package:tknowage/features/auth/domain/policies/verification_policy.dart';
import 'package:tknowage/features/kyc/domain/models/kyc_status_data.dart';

void main() {
  group('VerificationPolicy & VerificationProgress Tests', () {
    test('legacy AuthUser without verificationProgress preserves approved vs unverified compatibility', () {
      const legacyApproved = AuthUser(
        id: 'u1',
        name: 'Approved User',
        email: 'approved@example.com',
        phoneNumber: '9876543210',
        isPhoneVerified: true,
        isKycVerified: true,
      );

      expect(VerificationPolicy.canAccessHome(legacyApproved), isTrue);
      expect(VerificationPolicy.hasBankDetailsUpdated(legacyApproved), isTrue);
      expect(VerificationPolicy.canCheckout(legacyApproved), isTrue);
      expect(VerificationPolicy.canListBook(legacyApproved), isTrue);
      expect(VerificationPolicy.canRentAgain(legacyApproved), isTrue);
      expect(
        VerificationPolicy.resolveFlowStage(legacyApproved),
        AuthFlowStage.fullyAuthorized,
      );

      const legacyOtpOnly = AuthUser(
        id: 'u2',
        name: 'OTP User',
        email: 'otp@example.com',
        phoneNumber: '9876543210',
        isPhoneVerified: true,
        isKycVerified: false,
      );

      expect(VerificationPolicy.canAccessHome(legacyOtpOnly), isTrue);
      expect(VerificationPolicy.canCheckout(legacyOtpOnly), isTrue);
      expect(
        VerificationPolicy.canCheckout(legacyOtpOnly, isRental: true),
        isFalse,
      );
      expect(
        VerificationPolicy.resolveFlowStage(legacyOtpOnly),
        AuthFlowStage.homeLimited,
      );
    });

    test('server kyc Status: 0 (pending) routes to homeLimited, allows buy, blocks rent/list', () {
      const pendingUser = AuthUser(
        id: 'u_pending',
        name: 'Pending User',
        email: 'pending@example.com',
        phoneNumber: '9455366424',
        isPhoneVerified: true,
        isKycVerified: false,
        verificationProgress: VerificationProgress(
          isPhoneVerified: true,
          isAadhaarCompleted: true,
          isBankDetailsAdded: true,
          serverKycStatus: ServerKycStatus.pending,
          kycRemark: 'Un-Approved',
        ),
      );

      expect(VerificationPolicy.canAccessHome(pendingUser), isTrue);
      expect(
        VerificationPolicy.resolveFlowStage(pendingUser),
        AuthFlowStage.homeLimited,
      );
      expect(VerificationPolicy.canCheckout(pendingUser), isTrue);
      expect(
        VerificationPolicy.canCheckout(pendingUser, isRental: true),
        isFalse,
      );
      expect(VerificationPolicy.canListBook(pendingUser), isFalse);
      expect(VerificationPolicy.canRentAgain(pendingUser), isFalse);
      expect(
        VerificationPolicy.evaluateVerifiedActionGate(pendingUser),
        VerificationGateReason.kycPendingApproval,
      );
      expect(
        VerificationPolicy.resolveKycStatus(pendingUser),
        KycReviewStatus.underReview,
      );
      expect(
        VerificationPolicy.restrictionMessageFor(
          pendingUser,
          actionLabel: 'place an order',
        ),
        contains('pending admin approval'),
      );
    });

    test('server kyc Status: 2 (rejected) enters homeLimited, never forces KYC, and blocks transactions', () {
      const rejectedUser = AuthUser(
        id: 'u_rejected',
        name: 'Rejected User',
        email: 'rej@example.com',
        phoneNumber: '9876543210',
        isPhoneVerified: true,
        isKycVerified: false,
        verificationProgress: VerificationProgress(
          isPhoneVerified: true,
          isAadhaarCompleted: true,
          serverKycStatus: ServerKycStatus.rejected,
          kycRemark: 'Blurry Aadhaar front image',
        ),
      );

      expect(VerificationPolicy.canAccessHome(rejectedUser), isTrue);
      expect(
        VerificationPolicy.resolveFlowStage(rejectedUser),
        AuthFlowStage.homeLimited,
      );
      expect(
        VerificationPolicy.evaluateVerifiedActionGate(rejectedUser),
        VerificationGateReason.kycRejected,
      );
      expect(
        VerificationPolicy.resolveKycStatus(rejectedUser),
        KycReviewStatus.rejected,
      );
      expect(
        VerificationPolicy.profileStatusLabel(rejectedUser),
        'Rejected — Tap to Re-verify',
      );
      expect(
        VerificationPolicy.restrictionMessageFor(
          rejectedUser,
          actionLabel: 'list a book',
        ),
        contains('Blurry Aadhaar front image'),
      );
    });

    test('server kyc Status: 1 (approved) with skipped bank stays homeLimited until bank details added', () {
      const approvedWithoutBank = AuthUser(
        id: 'u_no_bank',
        name: 'Approved No Bank',
        email: 'nobank@example.com',
        phoneNumber: '9876543210',
        isPhoneVerified: true,
        isKycVerified: false,
        verificationProgress: VerificationProgress(
          isPhoneVerified: true,
          isAadhaarCompleted: true,
          isPanSkipped: true,
          isBankDetailsAdded: false,
          isBankDetailsSkipped: true,
          serverKycStatus: ServerKycStatus.approved,
        ),
      );

      expect(VerificationPolicy.canAccessHome(approvedWithoutBank), isTrue);
      expect(
        VerificationPolicy.hasBankDetailsUpdated(approvedWithoutBank),
        isFalse,
      );
      expect(
        VerificationPolicy.resolveFlowStage(approvedWithoutBank),
        AuthFlowStage.homeLimited,
      );
      expect(
        VerificationPolicy.evaluateVerifiedActionGate(approvedWithoutBank),
        VerificationGateReason.bankDetailsMissing,
      );
      expect(VerificationPolicy.canCheckout(approvedWithoutBank), isTrue);
      expect(
        VerificationPolicy.canCheckout(approvedWithoutBank, isRental: true),
        isFalse,
      );
      expect(VerificationPolicy.canListBook(approvedWithoutBank), isFalse);

      final nowWithBank = approvedWithoutBank.copyWith(
        isKycVerified: true,
        verificationProgress:
            approvedWithoutBank.verificationProgress!.copyWith(
          isBankDetailsAdded: true,
          isBankDetailsSkipped: false,
        ),
      );
      expect(VerificationPolicy.hasBankDetailsUpdated(nowWithBank), isTrue);
      expect(
        VerificationPolicy.resolveFlowStage(nowWithBank),
        AuthFlowStage.fullyAuthorized,
      );
      expect(VerificationPolicy.canCheckout(nowWithBank), isTrue);
      expect(VerificationPolicy.canListBook(nowWithBank), isTrue);
      expect(VerificationPolicy.canRentAgain(nowWithBank), isTrue);
    });

    test('fresh account (kyc: null) enters homeLimited immediately and gates rental checkout', () {
      const fresh = AuthUser(
        id: 'u_fresh',
        name: 'Fresh User',
        email: 'fresh@example.com',
        phoneNumber: '9197573260',
        isPhoneVerified: false,
        isKycVerified: false,
        verificationProgress: VerificationProgress(
          serverKycStatus: ServerKycStatus.notSubmitted,
        ),
      );

      expect(VerificationPolicy.canAccessHome(fresh), isTrue);
      expect(
        VerificationPolicy.resolveFlowStage(fresh, allowSignupCompletion: true),
        AuthFlowStage.homeLimited,
      );
      expect(
        VerificationPolicy.resolveFlowStage(fresh),
        AuthFlowStage.homeLimited,
      );
      expect(VerificationPolicy.canCheckout(fresh), isTrue);
      expect(VerificationPolicy.canCheckout(fresh, isRental: true), isFalse);
      expect(VerificationPolicy.canListBook(fresh), isFalse);
      expect(VerificationPolicy.canRentAgain(fresh), isFalse);

      final aadhaarSubmittedBankSkipped = fresh.copyWith(
        isPhoneVerified: true,
        verificationProgress: fresh.verificationProgress!.copyWith(
          isPhoneVerified: true,
          isAadhaarCompleted: true,
          isPanSkipped: true,
          isBankDetailsSkipped: true,
          serverKycStatus: ServerKycStatus.pending,
        ),
      );
      expect(VerificationPolicy.canAccessHome(aadhaarSubmittedBankSkipped), isTrue);
      expect(
        VerificationPolicy.resolveFlowStage(aadhaarSubmittedBankSkipped),
        AuthFlowStage.homeLimited,
      );
      expect(VerificationPolicy.canCheckout(aadhaarSubmittedBankSkipped), isTrue);
      expect(
        VerificationPolicy.canCheckout(
          aadhaarSubmittedBankSkipped,
          isRental: true,
        ),
        isFalse,
      );
    });

    test('AuthResponseDto maps wire kyc codes 0, 1, 2, null and round-trips VerificationProgress JSON', () {
      expect(AuthResponseDto.fromJson({'kyc': null}).serverKycStatus, ServerKycStatus.notSubmitted);
      expect(
        AuthResponseDto.fromJson({
          'kyc': {'Status': 0, 'Remark': 'Un-Approved'},
        }).serverKycStatus,
        ServerKycStatus.pending,
      );
      expect(
        AuthResponseDto.fromJson({
          'kyc': {'Status': 1, 'Remark': 'Approved'},
        }).serverKycStatus,
        ServerKycStatus.approved,
      );
      expect(
        AuthResponseDto.fromJson({
          'kyc': {'Status': 2, 'Remark': 'Rejected'},
        }).serverKycStatus,
        ServerKycStatus.rejected,
      );

      const original = VerificationProgress(
        isPhoneVerified: true,
        isAadhaarCompleted: true,
        isPanCompleted: false,
        isPanSkipped: true,
        isBankDetailsAdded: false,
        isBankDetailsSkipped: true,
        serverKycStatus: ServerKycStatus.pending,
        kycRemark: 'Un-Approved',
      );
      final restored = VerificationProgress.fromJson(original.toJson());
      expect(restored, equals(original));
    });
  });
}
