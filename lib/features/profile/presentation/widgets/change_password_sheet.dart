import 'dart:async';
import 'package:flutter/material.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/utils/app_validators.dart';
import '../../../../core/utils/context_extensions.dart';
import 'profile_sheet_container.dart';

typedef ChangePasswordCallback = FutureOr<void> Function({
  required String currentPassword,
  required String newPassword,
  required String confirmPassword,
});

/// Bottom sheet allowing the user to update their account password via
/// `POST /api/Auth/change-password`.
class ChangePasswordSheet extends StatefulWidget {
  final ChangePasswordCallback onSubmit;

  const ChangePasswordSheet({
    super.key,
    required this.onSubmit,
  });

  @override
  State<ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<ChangePasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isSaving = false;
  String? _errorText;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSaving = true;
      _errorText = null;
    });
    try {
      await widget.onSubmit(
        currentPassword: _currentController.text,
        newPassword: _newController.text,
        confirmPassword: _confirmController.text,
      );
      if (!mounted) return;
      AppNavigator.pop(context);
      context.showSuccessSnackBar('Password changed successfully');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorText = AppFailure.from(e).message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ProfileSheetContainer(
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Change Password',
                style: TextStyle(color: colors.onSurface, fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text('Choose a strong password you have not used recently.',
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13)),
            const SizedBox(height: 16),
            if (_errorText != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colors.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(_errorText!, style: TextStyle(color: colors.onErrorContainer, fontSize: 12)),
              ),
              const SizedBox(height: 12),
            ],
            _passwordField(
              colors: colors,
              controller: _currentController,
              label: 'Current Password',
              obscure: _obscureCurrent,
              onToggle: () => setState(() => _obscureCurrent = !_obscureCurrent),
              validator: (v) => AppValidators.required(v, 'Enter your current password'),
            ),
            const SizedBox(height: 12),
            _passwordField(
              colors: colors,
              controller: _newController,
              label: 'New Password',
              obscure: _obscureNew,
              onToggle: () => setState(() => _obscureNew = !_obscureNew),
              validator: AppValidators.strongPassword,
            ),
            const SizedBox(height: 12),
            _passwordField(
              colors: colors,
              controller: _confirmController,
              label: 'Confirm New Password',
              obscure: _obscureConfirm,
              onToggle: () => setState(() => _obscureConfirm = !_obscureConfirm),
              validator: (v) => AppValidators.confirmPassword(v, _newController.text),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: _isSaving
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: colors.onPrimary),
                      )
                    : const Text('Update Password', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _passwordField({
    required ColorScheme colors,
    required TextEditingController controller,
    required String label,
    required bool obscure,
    required VoidCallback onToggle,
    required FormFieldValidator<String> validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.lock_outline_rounded),
        suffixIcon: IconButton(
          onPressed: onToggle,
          icon: Icon(obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
        ),
        filled: true,
        fillColor: colors.surfaceContainerLow,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      ),
    );
  }
}
