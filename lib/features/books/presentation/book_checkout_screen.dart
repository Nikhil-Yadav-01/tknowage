import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/custom_button.dart';
import '../../../shared/presentation/components/verification_required_dialog.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import '../../address/presentation/providers/saved_addresses_controller.dart';
import '../../address/presentation/widgets/address_form_sheet.dart';
import '../../auth/domain/policies/verification_policy.dart';
import '../../auth/presentation/providers/auth_session_provider.dart';
import '../../wallet/data/repositories/fake_razorpay_repository.dart';
import '../domain/models/checkout_order.dart';
import 'providers/checkout_controller.dart';
import 'widgets/checkout_address_selector.dart';
import 'widgets/razorpay_payment_sheet.dart';

class BookCheckoutScreen extends ConsumerStatefulWidget {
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
  ConsumerState<BookCheckoutScreen> createState() => _BookCheckoutScreenState();
}

class _BookCheckoutScreenState extends ConsumerState<BookCheckoutScreen> {
  final name = TextEditingController();
  final mobile = TextEditingController();
  final address = TextEditingController();
  final formKey = GlobalKey<FormState>();

  SavedAddress? _selectedAddress;
  bool _initializedDefaultAddress = false;

  @override
  void dispose() {
    name.dispose();
    mobile.dispose();
    address.dispose();
    super.dispose();
  }

  void _onAddressSelected(SavedAddress selected) {
    setState(() {
      _selectedAddress = selected;
      address.text = selected.address;
    });
  }

  Future<void> _openNewAddressForm() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => AddressFormSheet(
        onSave: (structured) async {
          AppNavigator.pop(sheetContext);
          final controller =
              ref.read(savedAddressesControllerProvider.notifier);
          final added = await controller.addAddress(
            title: structured.title,
            address: structured.address,
            addressLine1: structured.addressLine1,
            addressLine2: structured.addressLine2,
            city: structured.city,
            stateName: structured.state,
            postalCode: structured.postalCode,
            country: structured.country,
            isDefault: structured.isDefault,
          );
          if (added != null && mounted) {
            _onAddressSelected(added);
          } else if (mounted) {
            context.showErrorSnackBar(
              controller.lastErrorMessage ?? 'Failed to add address',
            );
          }
        },
      ),
    );
  }

  Future<void> _handleSubmit() async {
    final authUser = ref.read(authSessionProvider).user;
    if (!VerificationPolicy.canCheckout(authUser)) {
      await showVerificationRequiredDialog(
        context,
        user: authUser,
        actionLabel: 'complete checkout',
      );
      return;
    }

    if (!formKey.currentState!.validate()) return;

    try {
      // 1. Initiate Razorpay Order Simulation
      final razorpayRepo = ref.read(razorpayRepositoryProvider);
      final rzpOrderId = await razorpayRepo.createRazorpayOrder(
        orderNo: 'ORD-${DateTime.now().millisecondsSinceEpoch}',
        amount: widget.total,
      );

      if (!mounted) return;

      // 2. Open Razorpay Payment Bottom Sheet
      final paymentResult = await RazorpayPaymentSheet.show(
        context,
        amount: widget.total,
        bookTitle: widget.bookTitle,
        razorpayOrderId: rzpOrderId,
        isRental: widget.isRental,
      );

      if (!mounted) return;

      if (paymentResult == null || !paymentResult.success) {
        context.showErrorSnackBar(
          paymentResult?.errorMessage ??
              'Payment cancelled. Order was not placed.',
        );
        return;
      }

      // 3. Verify Razorpay Payment Signature
      final verified = await razorpayRepo.verifyRazorpayPayment(
        orderNo: rzpOrderId,
        razorpayOrderId: paymentResult.razorpayOrderId ?? rzpOrderId,
        razorpayPaymentId: paymentResult.razorpayPaymentId ?? 'pay_sim_000',
        razorpaySignature: paymentResult.razorpaySignature ?? 'sig_sim_000',
      );

      if (!verified) {
        if (!mounted) return;
        context.showErrorSnackBar('Payment verification failed.');
        return;
      }

      // 4. Place Confirmed Order
      final order = await ref
          .read(checkoutControllerProvider.notifier)
          .placeOrder(
            bookTitle: widget.bookTitle,
            total: widget.total,
            isRental: widget.isRental,
            fullName: name.text.trim(),
            mobile: mobile.text.trim(),
            deliveryAddress: address.text.trim(),
            paymentId: paymentResult.razorpayPaymentId,
            paymentMethod: 'Razorpay',
          );

      if (!mounted) return;
      _showConfirmationDialog(order);
    } catch (_) {
      if (!mounted) return;
      context.showErrorSnackBar('Checkout failed. Please try again.');
    }
  }

  void _showConfirmationDialog(CheckoutOrder order) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final colors = ctx.colors;
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          icon: Icon(
            Icons.check_circle_rounded,
            color: colors.primary,
            size: 54,
          ),
          title: const Text(
            'Order Confirmed!',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Order ID: ${order.orderId}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              if (order.paymentId != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Razorpay Payment ID: ${order.paymentId}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: colors.primary,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                '${order.orderTypeLabel}: ${order.bookTitle}',
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
              Text(
                'Total Paid: ${order.formattedTotal}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Deliver to: ${order.deliveryAddress}',
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                AppNavigator.pop(ctx);
                AppNavigator.toHome(context, clearStack: true);
              },
              child: const Text('Back to Home'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final checkoutState = ref.watch(checkoutControllerProvider);
    final isSubmitting = checkoutState.isLoading;

    final addressesState = ref.watch(savedAddressesControllerProvider);
    final savedAddresses = addressesState.valueOrNull?.addresses ?? const [];

    if (!_initializedDefaultAddress && savedAddresses.isNotEmpty) {
      _initializedDefaultAddress = true;
      final defaultAddr = savedAddresses.firstWhere(
        (a) => a.isDefault,
        orElse: () => savedAddresses.first,
      );
      _selectedAddress = defaultAddr;
      if (address.text.isEmpty) {
        address.text = defaultAddr.address;
      }
    }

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
            CheckoutAddressSelector(
              addresses: savedAddresses,
              selectedAddress: _selectedAddress,
              onAddressSelected: _onAddressSelected,
              onAddNewAddress: _openNewAddressForm,
            ),
            TextFormField(
              controller: address,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Delivery Address',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty
                      ? 'Enter delivery address'
                      : null,
            ),
            const SizedBox(height: 20),
            Card(
              color: colors.surface,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: colors.outlineVariant.withAlpha(80)),
              ),
              child: ListTile(
                leading: Icon(
                  widget.isRental
                      ? Icons.access_time_rounded
                      : Icons.shopping_bag_outlined,
                  color: colors.primary,
                ),
                title: Text(
                  widget.bookTitle,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  widget.isRental ? 'Book Rental' : 'Book Purchase',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
                trailing: Text(
                  AppFormatters.rupee(widget.total),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: colors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Instant order confirmation. Track delivery from your profile.',
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
            ),
          ],
        ),
      ),
      bottomActionBar: CustomButton(
        text: 'Confirm & Place Order (${AppFormatters.rupee(widget.total)})',
        isLoading: isSubmitting,
        onPressed: isSubmitting ? null : _handleSubmit,
      ),
    );
  }
}

