import 'package:flutter/material.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/custom_button.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';

class BookCheckoutScreen extends StatefulWidget {
  const BookCheckoutScreen({
    super.key,
    required this.bookTitle,
    required this.total,
    this.isRental = false,
  });
  final String bookTitle;
  final double total;
  final bool isRental;
  @override
  State<BookCheckoutScreen> createState() => _BookCheckoutScreenState();
}

class _BookCheckoutScreenState extends State<BookCheckoutScreen> {
  final name = TextEditingController();
  final mobile = TextEditingController();
  final address = TextEditingController();
  final formKey = GlobalKey<FormState>();
  @override
  void dispose() {
    name.dispose();
    mobile.dispose();
    address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return FullPageShell(
      title: 'Checkout',
      padding: const EdgeInsets.all(20),
      maxWidth: 700,
      body: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Delivery Details',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: name,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter your name' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: mobile,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Mobile Number',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || !RegExp(r'^\d{10}$').hasMatch(v.trim())
                  ? 'Enter 10-digit mobile number'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: address,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Delivery Address',
                border: OutlineInputBorder(),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Enter delivery address'
                  : null,
            ),
            const SizedBox(height: 20),
            Card(
              color: colors.surface,
              child: ListTile(
                title: Text(
                  widget.bookTitle,
                  style: TextStyle(color: colors.onSurface),
                ),
                subtitle: Text(
                  widget.isRental ? 'Rental (daily rate)' : 'Buy',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
                trailing: Text(
                  AppFormatters.rupee(widget.total),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Demo checkout only. No payment or order is submitted.',
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
      bottomActionBar: CustomButton(
        text: AppStrings.continueAction,
        onPressed: () {
          if (!formKey.currentState!.validate()) return;
          showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Checkout Details Ready'),
              content: const Text(
                'The checkout form is valid. A real order needs payment and backend API integration.',
              ),
              actions: [
                TextButton(
                  onPressed: () => AppNavigator.pop(ctx),
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
