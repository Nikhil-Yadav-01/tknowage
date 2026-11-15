import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import 'bank_setup_widgets.dart';

class PaymentUpiSection extends StatelessWidget {
  final TextEditingController controller;
  final bool upiFormatValid;
  final VoidCallback onVerify;
  final ValueChanged<String> onChanged;

  const PaymentUpiSection({
    super.key,
    required this.controller,
    required this.upiFormatValid,
    required this.onVerify,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return BankSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.payments_rounded, color: colors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'UPI Verification',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                      ),
                    ),
                    Text(
                      'Fastest way to receive payments',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 19),
          Text(
            'UPI ID (e.g. username@bank)',
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.text,
                  decoration: InputDecoration(
                    hintText: 'alexreader@okaxis',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    filled: true,
                    fillColor: colors.surface,
                  ),
                  onChanged: onChanged,
                ),
              ),
              const SizedBox(width: 9),
              FilledButton(
                onPressed: onVerify,
                style: FilledButton.styleFrom(backgroundColor: colors.primary),
                child: const Text('Verify'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            upiFormatValid
                ? 'Format checked only — not verified with UPI provider.'
                : "We'll verify the registered name when a provider is connected.",
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
