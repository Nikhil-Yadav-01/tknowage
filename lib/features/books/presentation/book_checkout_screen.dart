import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/utils/app_validators.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/custom_button.dart';
import '../../../shared/presentation/components/verification_required_dialog.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import '../../address/presentation/providers/saved_addresses_controller.dart';
import '../../address/presentation/widgets/address_form_sheet.dart';
import '../../auth/domain/policies/verification_policy.dart';
import '../../auth/presentation/providers/auth_session_provider.dart';
import '../domain/models/checkout_coupon.dart';
import 'providers/checkout_controller.dart';
import 'widgets/checkout_address_selector.dart';
import 'widgets/checkout_coupon_section.dart';
import 'widgets/checkout_payment_mode_card.dart';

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
  final couponController = TextEditingController();
  final remarksController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  SavedAddress? _selectedAddress;
  bool _initializedDefaults = false;
  bool _initializedProfile = false;
  int _paymentModeId = 1; // 1 = Razorpay Online, 2 = Cash on Delivery
  AppliedCouponResult? _appliedCoupon;
  bool _isApplyingCoupon = false;

  double get _discountAmount => _appliedCoupon?.discountAmount ?? 0.0;
  double get _payableTotal =>
      _appliedCoupon?.finalTotal ??
      (widget.total - _discountAmount).clamp(0.0, double.infinity);

  @override
  void dispose() {
    name.dispose();
    mobile.dispose();
    address.dispose();
    couponController.dispose();
    remarksController.dispose();
    super.dispose();
  }

  void _onAddressSelected(SavedAddress selected) {
    setState(() {
      _selectedAddress = selected;
      address.text = selected.address;
    });
  }

  Future<void> _applyCoupon(String code) async {
    final clean = code.trim().toUpperCase();
    if (clean.isEmpty) {
      context.showWarningSnackBar('Enter a coupon code to apply.');
      return;
    }
    setState(() => _isApplyingCoupon = true);
    try {
      final result = await ref
          .read(checkoutControllerProvider.notifier)
          .applyCoupon(couponCode: clean, orderTotal: widget.total);
      if (!mounted) return;
      setState(() => _appliedCoupon = result);
      context.showSuccessSnackBar(
        result.message?.trim().isNotEmpty == true
            ? result.message!.trim()
            : 'Coupon $clean applied.',
      );
    } catch (error) {
      if (!mounted) return;
      context.showErrorSnackBar(AppFailure.from(error).message);
    } finally {
      if (mounted) setState(() => _isApplyingCoupon = false);
    }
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
            latitude: structured.latitude,
            longitude: structured.longitude,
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

    final selected = _selectedAddress;
    if (selected == null) {
      context.showWarningSnackBar(
        'Please select or add a saved delivery address.',
      );
      return;
    }

    try {
      final order = await ref
          .read(checkoutControllerProvider.notifier)
          .submitFullCheckout(
            bookTitle: widget.bookTitle,
            payableTotal: _payableTotal,
            isRental: widget.isRental,
            fullName: name.text.trim(),
            mobile: mobile.text.trim(),
            deliveryAddress: address.text.trim(),
            addressId: selected.addressUuid ?? selected.id,
            paymentModeId: _paymentModeId,
            couponCode: _appliedCoupon?.couponCode,
            discountAmount: _discountAmount,
            remarks: remarksController.text.trim(),
          );
      if (!mounted) return;
      AppNavigator.toOrderSuccess(context, order: order);
    } catch (error) {
      if (!mounted) return;
      context.showErrorSnackBar(AppFailure.from(error).message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isSubmitting = ref.watch(checkoutControllerProvider).isLoading;
    final authUser = ref.watch(authSessionProvider).user;
    final savedAddresses =
        ref.watch(savedAddressesControllerProvider).valueOrNull?.addresses ??
            const [];
    final coupons = ref.watch(availableCouponsProvider).valueOrNull ?? const [];

    if (!_initializedProfile && authUser != null) {
      _initializedProfile = true;
      if (name.text.isEmpty && authUser.name.trim().isNotEmpty) {
        name.text = authUser.name.trim();
      }
      final digits = AppValidators.normalizeMobile10Digits(authUser.phoneNumber);
      if (mobile.text.isEmpty && digits.length == 10) {
        mobile.text = digits;
      }
    }

    if (!_initializedDefaults && savedAddresses.isNotEmpty) {
      _initializedDefaults = true;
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
              readOnly: savedAddresses.isNotEmpty,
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
            const SizedBox(height: 16),
            CheckoutCouponSection(
              controller: couponController,
              availableCoupons: coupons,
              appliedCoupon: _appliedCoupon,
              isApplying: _isApplyingCoupon,
              onApply: _applyCoupon,
              onRemove: () => setState(() => _appliedCoupon = null),
            ),
            const SizedBox(height: 16),
            CheckoutPaymentModeCard(
              selectedModeId: _paymentModeId,
              onModeChanged: (mode) => setState(() => _paymentModeId = mode),
              remarksController: remarksController,
              bookTitle: widget.bookTitle,
              isRental: widget.isRental,
              subtotal: widget.total,
              discountAmount: _discountAmount,
            ),
          ],
        ),
      ),
      bottomActionBar: CustomButton(
        text: 'Confirm & Place Order (${AppFormatters.rupee(_payableTotal)})',
        isLoading: isSubmitting,
        onPressed: isSubmitting ? null : _handleSubmit,
      ),
    );
  }
}

