import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/location/location_service.dart';
import '../../../../core/utils/app_validators.dart';
import '../../../../shared/presentation/components/app_dialog.dart';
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
    builder: (dialogContext) => AppDialog(
      icon: isServiceOff
          ? Icons.location_off_rounded
          : Icons.my_location_rounded,
      tone: AppDialogTone.warning,
      title: isServiceOff
          ? 'Turn On Device Location'
          : 'Location Permission Needed',
      message: result.message ??
          'Please turn on device location so we can access your real coordinates and address details.',
      showCloseButton: true,
      actions: [
        AppDialogAction(
          label: 'Not Now',
          onPressed: () => Navigator.of(dialogContext).pop(),
        ),
        if (isServiceOff)
          AppDialogAction(
            label: 'Location Settings',
            isPrimary: true,
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await controller.openLocationSettings();
            },
          )
        else if (isForeverDenied)
          AppDialogAction(
            label: 'App Settings',
            isPrimary: true,
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await controller.openAppSettings();
            },
          )
        else
          AppDialogAction(
            label: 'Turn On & Retry',
            isPrimary: true,
            onPressed: () {
              Navigator.of(dialogContext).pop();
              onRetry();
            },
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
    builder: (dialogContext) => AppDialog(
      icon: Icons.location_searching_rounded,
      tone: AppDialogTone.warning,
      title: 'Turn On Location',
      message:
          'Real GPS coordinates have not been captured yet. Turn on your device location so we can verify your real coordinates, or choose to continue with your entered city & pincode.',
      showCloseButton: true,
      actions: [
        AppDialogAction(
          label: 'Turn On Location',
          isPrimary: true,
          onPressed: () {
            Navigator.of(dialogContext).pop(false);
            onEnableLocation();
          },
        ),
        AppDialogAction(
          label: 'Submit Without GPS',
          onPressed: () => Navigator.of(dialogContext).pop(true),
        ),
        AppDialogAction(
          label: 'Cancel',
          onPressed: () => Navigator.of(dialogContext).pop(false),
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
    builder: (dialogContext) => AppDialog(
      icon: Icons.phone_android_rounded,
      tone: AppDialogTone.info,
      title: 'Mobile Number Required',
      message:
          'Mobile number is missing from your account. Enter your 10-digit mobile number to receive a verification OTP.',
      showCloseButton: true,
      content: Form(
        key: key,
        child: AuthTextField(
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
      ),
      actions: [
        AppDialogAction(
          label: 'Cancel',
          onPressed: () => Navigator.of(dialogContext).pop(),
        ),
        AppDialogAction(
          label: 'Continue',
          isPrimary: true,
          onPressed: () {
            if (key.currentState?.validate() ?? false) {
              Navigator.of(dialogContext).pop(
                AppValidators.normalizeMobile10Digits(mobileCtrl.text),
              );
            }
          },
        ),
      ],
    ),
  );

  mobileCtrl.dispose();
  return result;
}
