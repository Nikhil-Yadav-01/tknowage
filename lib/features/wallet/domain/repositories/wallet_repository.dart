import '../models/wallet_feed_data.dart';

/// Abstract contract for Wallet operations and data retrieval.
abstract class WalletRepository {
  /// Fetches the aggregated wallet feed including balance, stats, and transactions.
  Future<WalletFeedData> getWalletFeed();

  /// Submits a withdrawal request to the user's primary bank account.
  Future<void> withdrawFunds(double amount);

  /// Adds funds to the user's wallet via UPI/Netbanking.
  Future<void> addMoney(double amount);
}
