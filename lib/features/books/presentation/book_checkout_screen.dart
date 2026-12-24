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
import '../domain/models/checkout_preview_summary.dart';
import 'providers/checkout_controller.dart';
import 'widgets/checkout_address_stage.dart';
import 'widgets/checkout_payment_stage.dart';
import 'widgets/checkout_step_indicator.dart';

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
  int _currentStep = 0; // 0 = Address, 1 = Summary & Payment
  int _paymentModeId = 1; // 1 = Razorpay Online, 2 = Cash on Delivery
  AppliedCouponResult? _appliedCoupon;
  bool _isApplyingCoupon = false;
  CheckoutPreviewSummary? _preview;
  bool _isLoadingPreview = false;
  String? _previewError;
  int _previewRequestId = 0;

  double get _discountAmount => _appliedCoupon?.discountAmount ?? 0.0;
  double get _effectiveSubtotal =>
      (_preview != null && _preview!.subTotal > 0)
          ? _preview!.subTotal
          : widget.total;
  double get _baseGrandTotal =>
      (_preview != null && _preview!.grandTotal > 0)
          ? _preview!.grandTotal
          : widget.total;
  double get _payableTotal =>
      (_baseGrandTotal - _discountAmount).clamp(0.0, double.infinity);
  bool get _isDeliveryUnavailable => _preview?.isDeliveryAvailable == false;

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
      _preview = null;
      _previewError = null;
    });
  }

  void _continueToSummary() {
    if (!(formKey.currentState?.validate() ?? false)) return;
    final selected = _selectedAddress;
    if (selected == null) {
      context.showWarningSnackBar(
        'Please select or add a saved delivery address.',
      );
      return;
    }
    final addressId = selected.addressUuid ?? selected.id;
    setState(() => _currentStep = 1);
    _loadCheckoutPreview(addressId);
  }

  void _backToAddressStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep = 0);
    }
  }

  Future<void> _loadCheckoutPreview(String? rawAddressId) async {
    final addressId = rawAddressId?.trim() ?? '';
    if (addressId.isEmpty) return;
    final reqId = ++_previewRequestId;
    setState(() {
      _isLoadingPreview = true;
      _previewError = null;
    });
    try {
      final summary = await ref
          .read(checkoutControllerProvider.notifier)
          .getCheckoutPreview(addressId: addressId);
      if (!mounted || reqId != _previewRequestId) return;
      setState(() {
        _preview = summary;
        _isLoadingPreview = false;
      });
    } catch (error) {
      if (!mounted || reqId != _previewRequestId) return;
      setState(() {
        _isLoadingPreview = false;
        _previewError = AppFailure.from(error).message;
      });
    }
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
          .applyCoupon(couponCode: clean, orderTotal: _effectiveSubtotal);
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
    if (!VerificationPolicy.canCheckout(authUser, isRental: widget.isRental)) {
      await showVerificationRequiredDialog(
        context,
        user: authUser,
        actionLabel: widget.isRental ? 'rent a book' : 'complete checkout',
      );
      return;
    }
    final selected = _selectedAddress;
    if (selected == null) {
      context.showWarningSnackBar(
        'Please select or add a saved delivery address.',
      );
      setState(() => _currentStep = 0);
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

    return PopScope(
      canPop: _currentStep == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _currentStep > 0) {
          _backToAddressStep();
        }
      },
      child: FullPageShell(
        title: _currentStep == 0 ? 'Checkout' : 'Summary & Payment',
        onBack: _currentStep == 0 ? null : _backToAddressStep,
        padding: const EdgeInsets.all(20),
        maxWidth: 700,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CheckoutStepIndicator(currentStep: _currentStep),
            const SizedBox(height: 20),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _currentStep == 0
                  ? CheckoutAddressStage(
                      key: const ValueKey('checkout-stage-address'),
                      formKey: formKey,
                      nameController: name,
                      mobileController: mobile,
                      addresses: savedAddresses,
                      selectedAddress: _selectedAddress,
                      onAddressSelected: _onAddressSelected,
                      onAddNewAddress: _openNewAddressForm,
                    )
                  : CheckoutPaymentStage(
                      key: const ValueKey('checkout-stage-payment'),
                      address: _selectedAddress!,
                      contactName: name.text.trim(),
                      contactMobile: mobile.text.trim(),
                      onChangeAddress: _backToAddressStep,
                      couponController: couponController,
                      availableCoupons: coupons,
                      appliedCoupon: _appliedCoupon,
                      isApplyingCoupon: _isApplyingCoupon,
                      onApplyCoupon: _applyCoupon,
                      onRemoveCoupon: () =>
                          setState(() => _appliedCoupon = null),
                      selectedModeId: _paymentModeId,
                      onModeChanged: (mode) =>
                          setState(() => _paymentModeId = mode),
                      remarksController: remarksController,
                      bookTitle: widget.bookTitle,
                      isRental: widget.isRental,
                      subtotal: widget.total,
                      discountAmount: _discountAmount,
                      preview: _preview,
                      isLoadingPreview: _isLoadingPreview,
                      previewError: _previewError,
                    ),
            ),
          ],
        ),
        bottomActionBar: _currentStep == 0
            ? CustomButton(
                text: 'Continue to Summary',
                onPressed: _continueToSummary,
              )
            : CustomButton(
                text:
                    'Confirm & Place Order (${AppFormatters.rupee(_payableTotal)})',
                isLoading: isSubmitting,
                isEnabled: !_isLoadingPreview && !_isDeliveryUnavailable,
                onPressed:
                    (isSubmitting || _isLoadingPreview || _isDeliveryUnavailable)
                        ? null
                        : _handleSubmit,
              ),
      ),
    );
  }
}

