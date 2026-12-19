import '../../../../core/network/api_client.dart';
import '../models/bank_account_details.dart';
import '../models/bank_setup_content.dart';
import '../models/payment_verification_data.dart';
import '../models/payout_methods_data.dart';
import '../models/wallet_feed_data.dart';
import '../models/wallet_payouts_data.dart';

/// Abstract contract for Wallet operations and data retrieval.
abstract class WalletRepository {
  /// Fetches the aggregated wallet feed including balance, stats, and transactions.
  Future<WalletFeedData> getWalletFeed();

  /// Fetches the aggregated wallet & payouts dashboard state.
  Future<WalletPayoutsData> getPayoutsData();

  /// Fetches the list of configured payout methods and schedule.
  Future<PayoutMethodsData> getPayoutMethods({
    PayoutMethodItem? initialBank,
    String? initialUpi,
    bool defaultToUpi = false,
  });

  /// Designates a payout method as the primary disbursement target.
  Future<void> setPrimaryPayoutMethod(String methodId);

  /// Removes a payout method from the user's account.
  Future<void> removePayoutMethod(String methodId);

  /// Adds a new payout method.
  Future<void> addPayoutMethod(PayoutMethodItem method);

  /// Resolves bank name and branch metadata from an IFSC code.
  Future<String?> lookupBankNameByIfsc(String ifsc);

  /// Validates and saves newly entered bank account details.
  Future<BankAccountDetails> validateAndSaveBankDetails(
    BankAccountDetails details,
  );

  /// Fetches the onboarding content and benefits for setting up a bank account.
  Future<BankSetupContent> getBankSetupContent();

  /// Submits a withdrawal request to the user's primary bank account.
  Future<void> withdrawFunds(double amount);

  /// Submits a formal payout disbursement request.
  Future<void> requestPayout(double amount);

  /// Adds funds to the user's wallet via UPI/Netbanking.
  Future<void> addMoney(double amount);

  /// Fetches initialization data for payment verification.
  Future<PaymentVerificationData> getPaymentVerificationData(
    PaymentVerificationQuery query,
  );

  /// Validates a UPI ID format and status.
  Future<bool> verifyUpiId(String upiId);

  /// Confirms and commits the payment verification and payout preference.
  Future<void> confirmPaymentVerification({
    required String bankName,
    required String accountLast4,
    required String accountHolder,
    required String accountType,
    required String ifsc,
    String? upiId,
    bool preferUpi = false,
  });
  /// Downloads a seller or buyer invoice PDF/file for [orderId].
  Future<DownloadedFile> downloadInvoice({
    required int orderId,
    bool isSellerInvoice = true,
  });
}
