import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/location/location_service.dart';
import '../../../../core/utils/app_validators.dart';
import '../providers/signup_controller.dart';
import 'auth_text_field.dart';

/// Prompts the user to enable device location services or grant permission.
Future<void> showSignupEnableLocationDialog(
  BuildContext context, {
  required LocationFetchResult result,
  required SignupController controller,
  required VoidCallback onRetry,
}) async {
  final isServiceOff = result.status == LocationFetchStatus.serviceDisabled;
  final isForeverDenied =
      result.status == LocationFetchStatus.permissionDeniedForever;

  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(
        isServiceOff ? 'Turn On Device Location' : 'Location Permission Needed',
      ),
      content: Text(
        result.message ??
            'Please turn on device location so we can access your real coordinates and address details.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Not Now'),
        ),
        if (isServiceOff)
          FilledButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await controller.openLocationSettings();
            },
            child: const Text('Location Settings'),
          )
        else if (isForeverDenied)
          FilledButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await controller.openAppSettings();
            },
            child: const Text('App Settings'),
          )
        else
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              onRetry();
            },
            child: const Text('Turn On & Retry'),
          ),
      ],
    ),
  );
}

/// Asks whether to submit registration without GPS coordinates or capture GPS.
Future<bool?> showSignupConfirmWithoutGpsDialog(
  BuildContext context, {
  required VoidCallback onEnableLocation,
}) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Turn On Location'),
      content: const Text(
        'Real GPS coordinates have not been captured yet. Turn on your device location so we can verify your real coordinates, or choose to continue with your entered city & pincode.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Submit Without GPS'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(dialogContext).pop(false);
            onEnableLocation();
          },
          child: const Text('Turn On Location'),
        ),
      ],
    ),
  );
}

/// Prompts for a 10-digit mobile number when missing prior to OTP/KYC.
Future<String?> showSignupMissingMobileDialog(BuildContext context) async {
  final mobileCtrl = TextEditingController();
  final key = GlobalKey<FormState>();

  final result = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Mobile Number Required'),
      content: Form(
        key: key,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Mobile number is missing from your account. Enter your 10-digit mobile number to receive a verification OTP.',
            ),
            const SizedBox(height: 16),
            AuthTextField(
              label: '10-Digit Mobile Number',
              hintText: '9876543210',
              controller: mobileCtrl,
              keyboardType: TextInputType.phone,
              validator: AppValidators.indianMobile,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (key.currentState?.validate() ?? false) {
              Navigator.of(dialogContext).pop(
                AppValidators.normalizeMobile10Digits(mobileCtrl.text),
              );
            }
          },
          child: const Text('Continue'),
        ),
      ],
    ),
  );

  mobileCtrl.dispose();
  return result;
}
