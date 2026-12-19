enum TransactionType { credit, processing }

enum TransactionCategory { bookRental, withdrawal, securityDeposit, other }

/// Pure Dart domain model representing a wallet transaction.
///
/// Has ZERO Flutter or Riverpod dependencies.
class WalletTransactionItem {
  final String id;
  final String title;
  final String date;
  final String status;
  final String amount;
  final TransactionType type;
  final TransactionCategory category;
  final int? invoiceOrderId;
  final bool isSellerInvoice;

  const WalletTransactionItem({
    required this.id,
    required this.title,
    required this.date,
    required this.status,
    required this.amount,
    required this.type,
    this.category = TransactionCategory.other,
    this.invoiceOrderId,
    this.isSellerInvoice = false,
  });

  WalletTransactionItem copyWith({
    String? id,
    String? title,
    String? date,
    String? status,
    String? amount,
    TransactionType? type,
    TransactionCategory? category,
    int? invoiceOrderId,
    bool? isSellerInvoice,
  }) {
    return WalletTransactionItem(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      status: status ?? this.status,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      invoiceOrderId: invoiceOrderId ?? this.invoiceOrderId,
      isSellerInvoice: isSellerInvoice ?? this.isSellerInvoice,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'date': date,
    'status': status,
    'amount': amount,
    'type': type.name,
    'category': category.name,
    if (invoiceOrderId != null) 'invoiceOrderId': invoiceOrderId,
    'isSellerInvoice': isSellerInvoice,
  };

  factory WalletTransactionItem.fromJson(Map<String, dynamic> json) =>
      WalletTransactionItem(
        id: json['id'] as String? ?? '',
        title: json['title'] as String,
        date: json['date'] as String,
        status: json['status'] as String,
        amount: json['amount'] as String,
        type: TransactionType.values.byName(
          json['type'] as String? ?? 'credit',
        ),
        category: TransactionCategory.values.byName(
          json['category'] as String? ?? 'other',
        ),
        invoiceOrderId: json['invoiceOrderId'] as int?,
        isSellerInvoice: json['isSellerInvoice'] as bool? ?? false,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WalletTransactionItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          date == other.date &&
          status == other.status &&
          amount == other.amount &&
          type == other.type &&
          category == other.category &&
          invoiceOrderId == other.invoiceOrderId &&
          isSellerInvoice == other.isSellerInvoice;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    date,
    status,
    amount,
    type,
    category,
    invoiceOrderId,
    isSellerInvoice,
  );
}
