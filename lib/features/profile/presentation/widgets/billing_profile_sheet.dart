import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/utils/app_validators.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../domain/models/billing_profile.dart';
import '../providers/profile_controller.dart';
import 'profile_sheet_container.dart';

/// Role-gated bottom sheet for editing seller/business GST billing details.
class BillingProfileSheet extends ConsumerStatefulWidget {
  const BillingProfileSheet({super.key});

  @override
  ConsumerState<BillingProfileSheet> createState() =>
      _BillingProfileSheetState();
}

class _BillingProfileSheetState extends ConsumerState<BillingProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _ctrls = {
    for (final k in const [
      'business', 'gstin', 'pan', 'phone', 'email', 'address', 'city', 'pincode', 'state',
    ])
      k: TextEditingController(),
  };
  List<GstStateOption> _states = const [];
  bool _isLoading = true;
  bool _isSaving = false;
  bool _canRetryLoad = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    for (final c in _ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _canRetryLoad = true;
      _loadError = null;
    });
    try {
      final ctrl = ref.read(profileControllerProvider.notifier);
      final p = await ctrl.loadBillingProfile();
      List<GstStateOption> states = const [];
      try {
        states = await ctrl.loadGstStates();
      } catch (_) {}
      if (!mounted) return;
      _states = states;
      _ctrls['business']!.text = p.businessName;
      _ctrls['gstin']!.text = p.gstin;
      _ctrls['pan']!.text = p.pan;
      _ctrls['phone']!.text = p.phone;
      _ctrls['email']!.text = p.email;
      _ctrls['address']!.text = p.address;
      _ctrls['city']!.text = p.city;
      _ctrls['pincode']!.text = p.pincode;
      _ctrls['state']!.text = p.stateCode;
      setState(() => _isLoading = false);
    } catch (e) {
      final failure = AppFailure.from(e);
      if (mounted) {
        setState(() {
          _isLoading = false;
          _loadError = failure.message;
          _canRetryLoad =
              !(failure is ServerFailure && failure.statusCode == 403);
        });
      }
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);
    try {
      await ref.read(profileControllerProvider.notifier).saveBillingProfile(
        BillingProfile(
          businessName: _ctrls['business']!.text,
          gstin: _ctrls['gstin']!.text,
          pan: _ctrls['pan']!.text,
          phone: _ctrls['phone']!.text,
          email: _ctrls['email']!.text,
          address: _ctrls['address']!.text,
          city: _ctrls['city']!.text,
          pincode: _ctrls['pincode']!.text,
          stateCode: _ctrls['state']!.text,
        ),
      );
      if (!mounted) return;
      AppNavigator.pop(context);
      context.showSuccessSnackBar('Business billing profile updated');
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      context.showErrorSnackBar(AppFailure.from(e).message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ProfileSheetContainer(
      maxHeightFactor: 0.85,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Business & GST Billing',
                  style: TextStyle(color: colors.onSurface, fontSize: 20, fontWeight: FontWeight.w700)),
              IconButton(onPressed: () => AppNavigator.pop(context), icon: const Icon(Icons.close)),
            ],
          ),
          const SizedBox(height: 8),
          if (_isLoading)
            const Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator())
          else if (_loadError != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                children: [
                  Text(_loadError!, style: TextStyle(color: colors.error)),
                  if (_canRetryLoad) ...[
                    const SizedBox(height: 10),
                    OutlinedButton(onPressed: _loadData, child: const Text('Try Again')),
                  ],
                ],
              ),
            )
          else
            Flexible(child: SingleChildScrollView(child: _buildForm(colors))),
        ],
      ),
    );
  }

  Widget _buildForm(ColorScheme colors) => Form(
        key: _formKey,
        child: Column(
          children: [
            _field(colors, 'business', 'Business Name',
                validator: (v) => AppValidators.required(v, 'Enter business name')),
            _field(colors, 'gstin', 'GSTIN'),
            _field(colors, 'pan', 'PAN'),
            _field(colors, 'phone', 'Phone', keyboardType: TextInputType.phone),
            _field(colors, 'email', 'Billing Email',
                keyboardType: TextInputType.emailAddress,
                validator: (v) => (v == null || v.trim().isEmpty) ? null : AppValidators.email(v)),
            _field(colors, 'address', 'Business Address'),
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(child: _field(colors, 'city', 'City', bottomPad: 0)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _field(colors, 'pincode', 'Pincode',
                        keyboardType: TextInputType.number, bottomPad: 0),
                  ),
                ],
              ),
            ),
            _states.isNotEmpty
                ? DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue:
                        _states.any((s) => s.code == _ctrls['state']!.text)
                            ? _ctrls['state']!.text
                            : null,
                    decoration: _inputDeco(colors, 'State'),
                    items: _states
                        .map((s) => DropdownMenuItem(
                              value: s.code,
                              child: Text('${s.name} (${s.code})',
                                  overflow: TextOverflow.ellipsis),
                            ))
                        .toList(),
                    onChanged: (v) => _ctrls['state']!.text = v ?? '',
                  )
                : _field(colors, 'state', 'State Code', bottomPad: 0),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: _isSaving
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: colors.onPrimary))
                    : const Text('Save Billing Profile',
                        style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      );

  Widget _field(ColorScheme colors, String key, String label,
          {TextInputType? keyboardType,
          FormFieldValidator<String>? validator,
          double bottomPad = 10}) =>
      Padding(
        padding: EdgeInsets.only(bottom: bottomPad),
        child: TextFormField(
            controller: _ctrls[key],
            keyboardType: keyboardType,
            validator: validator,
            decoration: _inputDeco(colors, label)),
      );

  InputDecoration _inputDeco(ColorScheme colors, String label) => InputDecoration(
        labelText: label,
        filled: true,
        fillColor: colors.surfaceContainerLow,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      );
}
