import '../models/wallet_feed_data.dart';
import '../models/wallet_payouts_data.dart';

/// Abstract contract for Wallet operations and data retrieval.
abstract class WalletRepository {
  /// Fetches the aggregated wallet feed including balance, stats, and transactions.
  Future<WalletFeedData> getWalletFeed();

  /// Fetches the aggregated wallet & payouts dashboard state.
  Future<WalletPayoutsData> getPayoutsData();

  /// Submits a withdrawal request to the user's primary bank account.
  Future<void> withdrawFunds(double amount);

  /// Submits a formal payout disbursement request.
  Future<void> requestPayout(double amount);

  /// Adds funds to the user's wallet via UPI/Netbanking.
  Future<void> addMoney(double amount);
}
