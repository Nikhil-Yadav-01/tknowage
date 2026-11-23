import 'package:flutter/material.dart';
import '../../../../core/utils/app_formatters.dart';
import '../../domain/models/wallet_transaction_item.dart';

export '../../domain/models/wallet_feed_data.dart';
export '../../domain/models/wallet_transaction_item.dart';

class WalletTransaction {
  final String title;
  final String subtitle;
  final String amount;
  final bool income;
  final IconData icon;

  const WalletTransaction({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.income,
    required this.icon,
  });
}

class WalletScreenTransaction {
  final String title;
  final String date;
  final String status;
  final String amount;
  final IconData icon;
  final TransactionType type;

  const WalletScreenTransaction({
    required this.title,
    required this.date,
    required this.status,
    required this.amount,
    required this.icon,
    required this.type,
  });
}

extension WalletTransactionItemX on WalletTransactionItem {
  WalletScreenTransaction toScreenTransaction() {
    final IconData icon = switch (category) {
      TransactionCategory.bookRental => Icons.auto_stories_rounded,
      TransactionCategory.withdrawal => Icons.account_balance_rounded,
      TransactionCategory.securityDeposit => Icons.verified_user_outlined,
      TransactionCategory.other => Icons.account_balance_wallet_outlined,
    };

    return WalletScreenTransaction(
      title: title,
      date: date,
      status: status,
      amount: amount,
      icon: icon,
      type: type,
    );
  }

  WalletTransaction toLegacyTransaction() {
    final IconData icon = switch (category) {
      TransactionCategory.bookRental => Icons.menu_book_rounded,
      TransactionCategory.withdrawal => Icons.account_balance_rounded,
      TransactionCategory.securityDeposit => Icons.verified_user_outlined,
      TransactionCategory.other => Icons.account_balance_wallet_outlined,
    };

    return WalletTransaction(
      title: title,
      subtitle: date,
      amount: amount.startsWith('+') || amount.startsWith('-')
          ? amount
          : (type == TransactionType.credit
              ? '+${AppFormatters.rupeeSymbol}$amount'
              : '-${AppFormatters.rupeeSymbol}$amount'),
      income: type == TransactionType.credit,
      icon: icon,
    );
  }
}

