import 'package:flutter/material.dart';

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

enum TransactionType { credit, processing }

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
