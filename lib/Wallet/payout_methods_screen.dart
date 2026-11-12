
import 'package:flutter/material.dart';
import 'bank_setup_screen.dart';
import 'bank_details_screen.dart';

class PayoutMethodItem {
  final String title;
  final String subtitle;
  final bool isBank;

  const PayoutMethodItem({
    required this.title,
    required this.subtitle,
    required this.isBank,
  });
}

class PayoutMethodsScreen extends StatefulWidget {
  final PayoutMethodItem? initialBank;
  final String? initialUpi;
  final bool defaultToUpi;

  const PayoutMethodsScreen({
    super.key,
    this.initialBank,
    this.initialUpi,
    this.defaultToUpi = false,
  });

  @override
  State<PayoutMethodsScreen> createState() =>
      _PayoutMethodsScreenState();
}

class _PayoutMethodsScreenState
    extends State<PayoutMethodsScreen> {
  late final List<PayoutMethodItem> methods;
  int primaryIndex = 0;

  @override
  void initState() {
    super.initState();

    methods = [
      if (widget.initialBank != null)
        widget.initialBank!,
      if (widget.initialUpi != null)
        PayoutMethodItem(
          title: widget.initialUpi!,
          subtitle: 'UPI ID • Verification pending',
          isBank: false,
        ),
    ];

    if (widget.defaultToUpi) {
      final index = methods.indexWhere(
            (method) => !method.isBank,
      );

      if (index >= 0) {
        primaryIndex = index;
      }
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message)),
      );
  }

  void _remove(int index) {
    if (index < 0 || index >= methods.length) return;

    setState(() {
      methods.removeAt(index);

      if (methods.isEmpty) {
        primaryIndex = 0;
      } else if (primaryIndex == index) {
        primaryIndex = 0;
      } else if (primaryIndex > index) {
        primaryIndex--;
      }
    });
  }

  void _menu(int index) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.star_outline),
                title: const Text('Set as Primary'),
                onTap: () {
                  setState(() {
                    primaryIndex = index;
                  });
                  Navigator.pop(sheetContext);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                ),
                title: const Text('Remove Method'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _remove(index);
                },
              ),
              ListTile(
                leading: const Icon(Icons.close),
                title: const Text('Cancel'),
                onTap: () => Navigator.pop(sheetContext),
              ),
            ],
          ),
        );
      },
    );
  }

  void _addAccount() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const BankDetailsScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bankBg,
      appBar: AppBar(
        backgroundColor: bankBg,
        foregroundColor: bankPrimary,
        title: const Text(
          'T9A',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              20, 20, 20, 30,
            ),
            children: [
              const Text(
                'Payout Methods',
                style: TextStyle(
                  color: bankInk,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Manage where you receive your earnings '
                    'from book sales and community tips.',
                style: TextStyle(color: bankMuted),
              ),

              const SizedBox(height: 24),

              if (methods.isEmpty)
                const BankSection(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'No payout methods yet. '
                          'Add a bank account to get started.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: bankMuted),
                    ),
                  ),
                ),

              // SAVED PAYOUT METHODS
              ...List.generate(methods.length, (index) {
                final item = methods[index];
                final isPrimary = index == primaryIndex;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 13),
                  child: BankSection(
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor:
                          const Color(0xFFD8EFFF),
                          child: Icon(
                            item.isBank
                                ? Icons.account_balance
                                : Icons.qr_code_2,
                            color: bankPrimary,
                          ),
                        ),

                        const SizedBox(width: 14),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: bankInk,
                                ),
                              ),

                              if (isPrimary) ...[
                                const SizedBox(height: 5),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Container(
                                    padding:
                                    const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                      const Color(0xFFBDE8FF),
                                      borderRadius:
                                      BorderRadius.circular(12),
                                    ),
                                    child: const Text(
                                      'PRIMARY',
                                      style: TextStyle(
                                        color: bankPrimary,
                                        fontSize: 9,
                                        fontWeight:
                                        FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],

                              const SizedBox(height: 5),

                              Text(
                                item.subtitle,
                                style: const TextStyle(
                                  color: bankMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),

                        IconButton(
                          icon: const Icon(Icons.more_vert),
                          onPressed: () => _menu(index),
                        ),
                      ],
                    ),
                  ),
                );
              }),

              const SizedBox(height: 12),

              // ADD ANOTHER ACCOUNT
              InkWell(
                onTap: _addAccount,
                borderRadius: BorderRadius.circular(15),
                child: Container(
                  height: 118,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: bankOutline,
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(15),
                    color: const Color(0xFFF0F7FC),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        backgroundColor: Color(0xFFDDF1FF),
                        child: Icon(
                          Icons.add,
                          color: bankPrimary,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'ADD ANOTHER ACCOUNT',
                        style: TextStyle(
                          color: bankPrimary,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 19),

              // PAYOUT SCHEDULE
              const BankSection(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Payout Schedule',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 13),
                    Text(
                      'NEXT PAYOUT',
                      style: TextStyle(
                        fontSize: 11,
                        color: bankMuted,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Not available',
                      style: TextStyle(
                        fontSize: 20,
                        color: bankPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 9),
                    Text(
                      'Payout schedule will appear '
                          'when connected to your account.',
                      style: TextStyle(
                        color: bankMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              // SECURE PAYOUTS INFORMATION
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF5ABCFF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Secure Payouts',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF004A6F),
                      ),
                    ),
                    SizedBox(height: 7),
                    Text(
                      'Add and verify payout methods '
                          'using your secure payment provider.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF004A6F),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              BankActionButton(
                text: 'Done',
                onPressed: () {
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  } else {
                    _message(
                      'Payout methods ready for API integration',
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
