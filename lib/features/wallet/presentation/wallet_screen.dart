// lib/WalletScreen/screens/wallet_screen.dart

import 'dart:ui';

import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  static const Color _primary = AppColors.primary;
  static const Color _primaryContainer = AppColors.primaryLight;
  static const Color _secondaryContainer = AppColors.secondaryContainer;
  static const Color _background = AppColors.backgroundLight;
  static const Color _surfaceContainer = AppColors.surfaceContainer;
  static const Color _surfaceContainerLow = AppColors.surfaceContainerLow;
  static const Color _outline = AppColors.outline;
  static const Color _outlineVariant = AppColors.outlineVariant;
  static const Color _onSurface = AppColors.onSurface;
  static const Color _onSurfaceVariant = AppColors.onSurfaceVariant;
  static const Color _success = AppColors.success;

  bool _isWithdrawing = false;
  bool _isAddingMoney = false;

  final List<_WalletTransaction> _transactions = const [
    _WalletTransaction(
      title: 'Rental Earnings - Atomic Habits',
      date: 'Oct 24, 2023',
      status: 'Completed',
      amount: '+₹120.00',
      icon: Icons.auto_stories_rounded,
      type: _TransactionType.credit,
    ),
    _WalletTransaction(
      title: 'Withdrawal to HDFC Bank',
      date: 'Oct 22, 2023',
      status: 'Processing',
      amount: '-₹1,000.00',
      icon: Icons.account_balance_rounded,
      type: _TransactionType.processing,
    ),
    _WalletTransaction(
      title: 'Security Deposit Refund',
      date: 'Oct 18, 2023',
      status: 'Completed',
      amount: '+₹500.00',
      icon: Icons.verified_user_outlined,
      type: _TransactionType.credit,
    ),
    _WalletTransaction(
      title: 'Rental Earnings - Dune',
      date: 'Oct 15, 2023',
      status: 'Completed',
      amount: '+₹180.00',
      icon: Icons.auto_stories_rounded,
      type: _TransactionType.credit,
    ),
  ];

  void _handleBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _withdrawFunds() async {
    if (_isWithdrawing) return;

    setState(() {
      _isWithdrawing = true;
    });

    await Future<void>.delayed(
      const Duration(milliseconds: 700),
    );

    if (!mounted) return;

    setState(() {
      _isWithdrawing = false;
    });

    _showWithdrawSheet();
  }

  Future<void> _addMoney() async {
    if (_isAddingMoney) return;

    setState(() {
      _isAddingMoney = true;
    });

    await Future<void>.delayed(
      const Duration(milliseconds: 600),
    );

    if (!mounted) return;

    setState(() {
      _isAddingMoney = false;
    });

    _showAddMoneySheet();
  }

  void _showWithdrawSheet() {
    final TextEditingController amountController =
    TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(
              20,
              12,
              20,
              24,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(28),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 5,
                      decoration: BoxDecoration(
                        color: _outlineVariant,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Withdraw Funds',
                    style: TextStyle(
                      color: _onSurface,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Available balance: ₹2,450.00',
                    style: TextStyle(
                      color: _onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Withdrawal amount',
                      prefixText: '₹ ',
                      filled: true,
                      fillColor: _surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _surfaceContainerLow,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.account_balance_outlined,
                          color: _primary,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                'HDFC Bank',
                                style: TextStyle(
                                  color: _onSurface,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Account ending in 4821',
                                style: TextStyle(
                                  color: _outline,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: _outline,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        final String amount =
                        amountController.text.trim();

                        if (amount.isEmpty) {
                          return;
                        }

                        Navigator.of(sheetContext).pop();

                        _showMessage(
                          '₹$amount withdrawal request submitted',
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Confirm Withdrawal',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ).whenComplete(amountController.dispose);
  }

  void _showAddMoneySheet() {
    final TextEditingController amountController =
    TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(
              20,
              12,
              20,
              24,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(28),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 5,
                      decoration: BoxDecoration(
                        color: _outlineVariant,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Add Money',
                    style: TextStyle(
                      color: _onSurface,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Add funds securely to your T9A wallet.',
                    style: TextStyle(
                      color: _onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Amount',
                      prefixText: '₹ ',
                      filled: true,
                      fillColor: _surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Row(
                    children: [
                      Expanded(
                        child: _PaymentMethodCard(
                          icon: Icons.account_balance_outlined,
                          title: 'UPI',
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _PaymentMethodCard(
                          icon: Icons.credit_card_rounded,
                          title: 'Card',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        final String amount =
                        amountController.text.trim();

                        if (amount.isEmpty) {
                          return;
                        }

                        Navigator.of(sheetContext).pop();

                        _showMessage(
                          '₹$amount added to wallet',
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Continue',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ).whenComplete(amountController.dispose);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  24,
                  20,
                  32,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 900,
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        _buildBalanceCard(),
                        const SizedBox(height: 26),
                        _buildQuickStats(),
                        const SizedBox(height: 30),
                        _buildTransactionHistory(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 14,
          sigmaY: 14,
        ),
        child: Container(
          height: 66,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.78),
            border: const Border(
              bottom: BorderSide(
                color: Color(0x33BDC8D1),
              ),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 12,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: _handleBack,
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: _onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 4),
              const Expanded(
                child: Text(
                  'Wallet',
                  style: TextStyle(
                    color: _onSurface,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                onPressed: () {
                  _showMessage('Wallet help');
                },
                icon: const Icon(
                  Icons.help_outline_rounded,
                  color: _onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 4),
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _primaryContainer,
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: Image.network(
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuAlc5no8RCtBF8ZhBdUVvsPzYHsv99F9-ZnUE9dREsoW1mCyIwlVbYzEQ0QlxmQ_5jzsMrK9dCdQgFTrJeOChDKjXF6izLRfCoSzxBXbQFDoVwneqrhCtT1WRwQK3rc-sAAOU4yfJ5o1COvCZ0SPQpmREqJaH20DqB0nia4uSnmBKvflpU5scOOOVlMNvOyunGKmAeOwPNRG-H0iJ_tRiXYKFzf9hsM0cozJpKJumRqHbH4noeRZfNFUA',
                    fit: BoxFit.cover,
                    errorBuilder: (
                        context,
                        error,
                        stackTrace,
                        ) {
                      return const ColoredBox(
                        color: _surfaceContainer,
                        child: Icon(
                          Icons.person_rounded,
                          color: _primary,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: _outlineVariant.withValues(alpha: 0.35),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 18,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -70,
            right: -50,
            child: _GlowCircle(
              color: _primaryContainer.withValues(alpha: 0.18),
            ),
          ),
          Positioned(
            bottom: -80,
            left: -60,
            child: _GlowCircle(
              color: _secondaryContainer.withValues(alpha: 0.14),
            ),
          ),
          Column(
            children: [
              const Text(
                'Total Balance',
                style: TextStyle(
                  color: _onSurfaceVariant,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                '₹2,450.00',
                style: TextStyle(
                  color: _onSurface,
                  fontSize: 38,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 28),
              LayoutBuilder(
                builder: (context, constraints) {
                  final bool vertical =
                      constraints.maxWidth < 430;

                  final Widget withdrawButton = SizedBox(
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: _isWithdrawing
                          ? null
                          : _withdrawFunds,
                      icon: _isWithdrawing
                          ? const SizedBox(
                        width: 19,
                        height: 19,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : const Icon(
                        Icons.payments_outlined,
                      ),
                      label: Text(
                        _isWithdrawing
                            ? 'Loading...'
                            : 'Withdraw Funds',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryContainer,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor:
                        _primaryContainer.withValues(alpha: 0.65),
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        textStyle: const TextStyle(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  );

                  final Widget addMoneyButton = SizedBox(
                    height: 54,
                    child: OutlinedButton.icon(
                      onPressed:
                      _isAddingMoney ? null : _addMoney,
                      icon: _isAddingMoney
                          ? const SizedBox(
                        width: 19,
                        height: 19,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: _primary,
                        ),
                      )
                          : const Icon(
                        Icons.add_circle_outline_rounded,
                      ),
                      label: Text(
                        _isAddingMoney
                            ? 'Loading...'
                            : 'Add Money',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _primary,
                        side: const BorderSide(
                          color: _primary,
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        textStyle: const TextStyle(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  );

                  if (vertical) {
                    return Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: withdrawButton,
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: addMoneyButton,
                        ),
                      ],
                    );
                  }

                  return Row(
                    children: [
                      Expanded(child: withdrawButton),
                      const SizedBox(width: 14),
                      Expanded(child: addMoneyButton),
                    ],
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats() {
    return Row(
      children: [
        Expanded(
          child: _WalletStatCard(
            icon: Icons.schedule_rounded,
            title: 'Pending Payouts',
            amount: '₹450.00',
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _WalletStatCard(
            icon: Icons.trending_up_rounded,
            title: 'Total Earned',
            amount: '₹12,890.00',
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionHistory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Transaction History',
                style: TextStyle(
                  color: _onSurface,
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                _showMessage('Showing all transactions');
              },
              child: const Text(
                'View All',
                style: TextStyle(
                  color: _primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ...List<Widget>.generate(
          _transactions.length,
              (index) {
            final _WalletTransaction transaction =
            _transactions[index];

            return Padding(
              padding: EdgeInsets.only(
                bottom: index == _transactions.length - 1
                    ? 0
                    : 12,
              ),
              child: _TransactionCard(
                transaction: transaction,
                onTap: () {
                  _showMessage(transaction.title);
                },
              ),
            );
          },
        ),
      ],
    );
  }
}

class _WalletStatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String amount;

  const _WalletStatCard({
    required this.icon,
    required this.title,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _WalletScreenState._surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _WalletScreenState._outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: _WalletScreenState._onSurfaceVariant,
                size: 20,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _WalletScreenState._onSurfaceVariant,
                    fontSize: 9,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amount,
              style: const TextStyle(
                color: _WalletScreenState._onSurface,
                fontSize: 21,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  final _WalletTransaction transaction;
  final VoidCallback onTap;

  const _TransactionCard({
    required this.transaction,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool completed =
        transaction.type == _TransactionType.credit;

    final Color amountColor = completed
        ? _WalletScreenState._success
        : _WalletScreenState._onSurface;

    final Color statusColor = completed
        ? _WalletScreenState._success
        : _WalletScreenState._primaryContainer;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color:
              _WalletScreenState._outlineVariant.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _WalletScreenState._surfaceContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  transaction.icon,
                  color: completed
                      ? _WalletScreenState._primary
                      : _WalletScreenState._onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _WalletScreenState._onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 7,
                      runSpacing: 4,
                      children: [
                        Text(
                          transaction.date,
                          style: const TextStyle(
                            color: _WalletScreenState
                                ._onSurfaceVariant,
                            fontSize: 11,
                          ),
                        ),
                        Container(
                          width: 4,
                          height: 4,
                          decoration: const BoxDecoration(
                            color: _WalletScreenState._outlineVariant,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Text(
                          transaction.status,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                transaction.amount,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: amountColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentMethodCard extends StatelessWidget {
  final IconData icon;
  final String title;

  const _PaymentMethodCard({
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 78,
      decoration: BoxDecoration(
        color: _WalletScreenState._surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _WalletScreenState._outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: _WalletScreenState._primary,
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: const TextStyle(
              color: _WalletScreenState._onSurface,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  final Color color;

  const _GlowCircle({
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(
        sigmaX: 35,
        sigmaY: 35,
      ),
      child: Container(
        width: 150,
        height: 150,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _WalletTransaction {
  final String title;
  final String date;
  final String status;
  final String amount;
  final IconData icon;
  final _TransactionType type;

  const _WalletTransaction({
    required this.title,
    required this.date,
    required this.status,
    required this.amount,
    required this.icon,
    required this.type,
  });
}

enum _TransactionType {
  credit,
  processing,
}