
import 'package:flutter/material.dart';
import 'bank_setup_screen.dart';
import 'payout_methods_screen.dart';

class PaymentVerificationScreen extends StatefulWidget {
  final String bankName;
  final String accountLast4;
  final String accountHolder;
  final String accountType;
  final String ifsc;

  const PaymentVerificationScreen({
    super.key,
    required this.bankName,
    required this.accountLast4,
    required this.accountHolder,
    required this.accountType,
    required this.ifsc,
  });

  @override
  State<PaymentVerificationScreen> createState() =>
      _PaymentVerificationScreenState();
}

class _PaymentVerificationScreenState
    extends State<PaymentVerificationScreen> {
  final TextEditingController upi = TextEditingController();

  bool preferUpi = false;
  bool upiFormatValid = false;

  @override
  void dispose() {
    upi.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message)),
      );
  }

  void _verifyUpi() {
    final upiId = upi.text.trim();

    final valid = RegExp(
      r'^[a-zA-Z0-9._-]+@[a-zA-Z0-9.-]+$',
    ).hasMatch(upiId);

    setState(() {
      upiFormatValid = valid;
    });

    _showMessage(
      valid
          ? 'UPI ID format valid. Real verification requires a payout API.'
          : 'Enter a valid UPI ID',
    );
  }

  void _next() {
    if (preferUpi && !upiFormatValid) {
      _showMessage('Please validate your UPI ID first.');
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PayoutMethodsScreen(
          initialBank: PayoutMethodItem(
            title:
            '${widget.bankName} •••• ${widget.accountLast4}',
            subtitle:
            '${widget.accountType} Account • ${widget.accountHolder}',
            isBank: true,
          ),
          initialUpi: upiFormatValid
              ? upi.text.trim()
              : null,
          defaultToUpi: preferUpi && upiFormatValid,
        ),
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
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Chip(
                    label: Text('Phase 5 of 6'),
                    backgroundColor: Color(0xFFDDF1FF),
                  ),
                  Text(
                    'Bank Verification',
                    style: TextStyle(
                      color: bankMuted,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              const Text(
                'Payment Verification',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: bankInk,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Securely verify your payout details to receive '
                    'earnings from your book sales.',
                style: TextStyle(
                  color: bankMuted,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 20),

              // BANK ACCOUNT STATUS
              BankSection(
                child: Column(
                  children: [
                    Container(
                      width: 118,
                      height: 118,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE9F5FF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.verified_user_outlined,
                        size: 65,
                        color: bankPrimary,
                      ),
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'Bank Account Added',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      'Account ending in •••• '
                          '${widget.accountLast4} is ready for verification.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: bankMuted),
                    ),

                    const SizedBox(height: 15),

                    const Chip(
                      avatar: Icon(
                        Icons.schedule_outlined,
                        color: bankPrimary,
                        size: 17,
                      ),
                      label: Text('Verification Pending'),
                      backgroundColor: Color(0xFFE1F2FF),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Bank account ownership verification '
                          'has not been performed yet.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: bankMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // UPI VERIFICATION
              BankSection(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.payments_rounded,
                          color: bankPrimary,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                'UPI Verification',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Fastest way to receive payments',
                                style: TextStyle(
                                  color: bankMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 19),

                    const Text(
                      'UPI ID (e.g. username@bank)',
                      style: TextStyle(color: bankMuted),
                    ),

                    const SizedBox(height: 8),

                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: upi,
                            keyboardType: TextInputType.text,
                            decoration: InputDecoration(
                              hintText: 'alexreader@okaxis',
                              border: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.circular(10),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            onChanged: (_) {
                              if (upiFormatValid) {
                                setState(() {
                                  upiFormatValid = false;
                                });
                              }
                            },
                          ),
                        ),

                        const SizedBox(width: 9),

                        FilledButton(
                          onPressed: _verifyUpi,
                          style: FilledButton.styleFrom(
                            backgroundColor: bankPrimary,
                          ),
                          child: const Text('Verify'),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Text(
                      upiFormatValid
                          ? 'Format checked only — not verified with UPI provider.'
                          : "We'll verify the registered name when a provider is connected.",
                      style: const TextStyle(
                        color: bankMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // PREFERRED PAYOUT METHOD
              BankSection(
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Preferred Payout Method',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Choose your default settlement account',
                            style: TextStyle(
                              color: bankMuted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Text(
                      preferUpi ? 'UPI' : 'Bank',
                      style: const TextStyle(
                        color: bankPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Switch(
                      value: preferUpi,
                      onChanged: (value) {
                        setState(() {
                          preferUpi = value;
                        });
                      },
                      activeThumbColor: bankPrimary,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              BankActionButton(
                text: 'Continue to Final Step',
                icon: Icons.arrow_forward,
                onPressed: _next,
              ),

              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Back to Bank Details'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
