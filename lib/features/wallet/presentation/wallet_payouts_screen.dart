import 'bank_setup_screen.dart';

import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class WalletPayoutsScreen extends StatefulWidget {
  const WalletPayoutsScreen({super.key});

  @override
  State<WalletPayoutsScreen> createState() =>
      _WalletPayoutsScreenState();
}

class _WalletPayoutsScreenState extends State<WalletPayoutsScreen> {
  static const Color primary = AppColors.primary;
  static const Color primaryLight = AppColors.primaryLight;
  static const Color background = AppColors.backgroundAlt;
  static const Color secondary = AppColors.secondary;
  static const Color textColor = AppColors.darkText;
  static const Color secondaryText = AppColors.bodyText;
  static const Color outline = AppColors.outlineVariant;

  static const double balance = 1284.50;

  final List<Map<String, dynamic>> transactions = [
    {
      'title': 'Rental Income: Atomic Habits',
      'subtitle': 'Oct 24, 2023 \u2022 14 days',
      'amount': '+\$12.40',
      'income': true,
      'icon': Icons.menu_book_rounded,
    },
    {
      'title': 'Payout to Bank Account',
      'subtitle': 'Oct 22, 2023 \u2022 Ref: #8291',
      'amount': '-\$450.00',
      'income': false,
      'icon': Icons.account_balance_rounded,
    },
    {
      'title': 'Rental Income: Dune',
      'subtitle': 'Oct 20, 2023 \u2022 7 days',
      'amount': '+\$8.50',
      'income': true,
      'icon': Icons.menu_book_rounded,
    },
    {
      'title': 'Rental Income: Sapiens',
      'subtitle': 'Oct 18, 2023 \u2022 30 days',
      'amount': '+\$22.00',
      'income': true,
      'icon': Icons.menu_book_rounded,
    },
  ];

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

  void _openWithdrawSheet() {
    final amountController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(28),
              ),
            ),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 44,
                          height: 5,
                          decoration: BoxDecoration(
                            color: outline,
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Withdraw Funds',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Available Balance: \$1,284.50',
                        style: TextStyle(
                          color: secondaryText,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: amountController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Withdrawal Amount',
                          prefixText: '\$ ',
                          filled: true,
                          fillColor: const Color(0xFFF0F4F9),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (value) {
                          final amount = double.tryParse(
                            value?.trim() ?? '',
                          );

                          if (amount == null || !amount.isFinite) {
                            return 'Enter a valid amount';
                          }
                          if (amount <= 0) {
                            return 'Amount must be greater than zero';
                          }
                          if (amount > balance) {
                            return 'Insufficient balance';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0F4F9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Demo only. Connect a verified bank account '
                              'and withdrawal API to enable real payouts.',
                          style: TextStyle(
                            color: secondaryText,
                            fontSize: 12,
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () {
                            if (!formKey.currentState!.validate()) {
                              return;
                            }

                            Navigator.pop(sheetContext);
                            _showMessage(
                              'Amount validated. Payout API is not connected.',
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Continue',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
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
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 1,
        shadowColor: Colors.black12,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: primary,
          ),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'Wallet & Payouts',
          style: TextStyle(
            color: primary,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 19,
              backgroundColor: Color(0xFFC7E7FF),
              child: Icon(Icons.person, color: primary),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
            children: [
              _balanceCard(),
              const SizedBox(height: 20),
              _statisticsSection(),
              const SizedBox(height: 20),
              _earningsChart(),
              const SizedBox(height: 26),
              _recentActivity(),
              const SizedBox(height: 26),
              _securityCard(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _bottomNavigation(),
    );
  }

  Widget _balanceCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(225),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE0E8ED),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 18,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total Balance',
            style: TextStyle(
              color: secondaryText,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 9),
          const FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              '\$1,284.50',
              style: TextStyle(
                color: primary,
                fontSize: 39,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Row(
            children: [
              Icon(
                Icons.schedule,
                color: secondaryText,
                size: 16,
              ),
              SizedBox(width: 5),
              Text(
                'Pending: \$45.00',
                style: TextStyle(
                  fontSize: 12,
                  color: secondaryText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BankSetupScreen())),
              icon: const Icon(
                Icons.account_balance_wallet_outlined,
                size: 19,
              ),
              label: const Text(
                'Withdraw',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryLight,
                foregroundColor: const Color(0xFF004462),
                elevation: 0,
                shape: const StadiumBorder(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statisticsSection() {
    return Row(
      children: [
        Expanded(
          child: _statCard(
            title: 'This Month Earnings',
            value: '\$320.80',
            footer: '+12%',
            icon: Icons.trending_up,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _statCard(
            title: 'Total Books Rented Out',
            value: '42',
            footer: 'active rentals',
            icon: Icons.menu_book_outlined,
          ),
        ),
      ],
    );
  }

  Widget _statCard({
    required String title,
    required String value,
    required String footer,
    required IconData icon,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 140),
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: secondaryText,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                color: secondary,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Icon(
                icon,
                size: 15,
                color: primary,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  footer,
                  style: const TextStyle(
                    fontSize: 11,
                    color: secondaryText,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _earningsChart() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Earning Trends',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                'Last 7 Days',
                style: TextStyle(
                  color: secondaryText,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 155,
            child: CustomPaint(
              painter: EarningsChartPainter(),
            ),
          ),
          const SizedBox(height: 12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Mon', style: TextStyle(fontSize: 10)),
              Text('Tue', style: TextStyle(fontSize: 10)),
              Text('Wed', style: TextStyle(fontSize: 10)),
              Text('Thu', style: TextStyle(fontSize: 10)),
              Text('Fri', style: TextStyle(fontSize: 10)),
              Text('Sat', style: TextStyle(fontSize: 10)),
              Text('Sun', style: TextStyle(fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _recentActivity() {
    return Column(
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Recent Activity',
                style: TextStyle(
                  color: textColor,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                _showMessage(
                  'All transactions API not connected',
                );
              },
              child: const Text(
                'See All',
                style: TextStyle(color: primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...transactions.map(
              (transaction) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _transactionCard(transaction),
          ),
        ),
      ],
    );
  }

  Widget _transactionCard(
      Map<String, dynamic> transaction,
      ) {
    final bool income = transaction['income'] as bool;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: income
                  ? primary.withAlpha(24)
                  : const Color(0xFFDEE3E8),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              transaction['icon'] as IconData,
              color: income ? primary : secondaryText,
              size: 23,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction['title'] as String,
                  maxLines: 2,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: textColor,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  transaction['subtitle'] as String,
                  style: const TextStyle(
                    fontSize: 11,
                    color: secondaryText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            transaction['amount'] as String,
            style: TextStyle(
              color: income ? primary : secondaryText,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _securityCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF5FC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: outline.withAlpha(70),
        ),
      ),
      child: const Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.white,
            radius: 24,
            child: Icon(
              Icons.verified_user,
              color: primary,
              size: 27,
            ),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Verified Account',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'All payments are secured with bank-grade encryption',
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomNavigation() {
    const items = [
      (Icons.home_outlined, 'Home'),
      (Icons.menu_book_outlined, 'Market'),
      (Icons.account_balance_wallet, 'Wallet'),
      (Icons.person_outline, 'Profile'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0xFFE4E9EE)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 8,
          ),
          child: Row(
            children: List.generate(items.length, (index) {
              final selected = index == 2;

              return Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () {
                    if (index == 3) {
                      Navigator.maybePop(context);
                    } else if (index != 2) {
                      _showMessage(
                        '${items[index].$2} navigation not connected',
                      );
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? primaryLight.withAlpha(75)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          items[index].$1,
                          color: selected ? primary : secondaryText,
                          size: 23,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          items[index].$2,
                          style: TextStyle(
                            color: selected
                                ? primary
                                : secondaryText,
                            fontSize: 11,
                            fontWeight: selected
                                ? FontWeight.bold
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: outline.withAlpha(75),
      ),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0D000000),
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ],
    );
  }
}

// Earnings chart based on Stitch mock chart
class EarningsChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final points = [
      const Offset(0, 0.80),
      const Offset(0.16, 0.70),
      const Offset(0.33, 0.85),
      const Offset(0.50, 0.60),
      const Offset(0.66, 0.55),
      const Offset(0.83, 0.40),
      const Offset(1, 0.20),
    ];

    final path = Path();

    for (int i = 0; i < points.length; i++) {
      final point = Offset(
        points[i].dx * size.width,
        points[i].dy * size.height,
      );

      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0x5535B6F6),
          Color(0x0035B6F6),
        ],
      ).createShader(
        Rect.fromLTWH(0, 0, size.width, size.height),
      );

    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = const Color(0xFF00658E)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(
      covariant EarningsChartPainter oldDelegate,
      ) {
    return false;
  }
}
