import 'package:flutter/material.dart';

import '../../../../core/navigation/app_navigator.dart';
import '../../../../shared/presentation/components/app_dialog.dart';
import '../../domain/models/profile_image_upload.dart';
import 'billing_profile_sheet.dart';
import 'change_password_sheet.dart';
import 'edit_profile_sheet.dart';
import 'referral_sheet.dart';

void showEditProfileSheet(
  BuildContext context, {
  String initialName = '',
  String initialEmail = '',
  String initialProfileImageUrl = '',
  Future<ProfileImageUpload?> Function()? pickImageOverride,
  required EditProfileSaveCallback onSave,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => EditProfileSheet(
      initialName: initialName,
      initialEmail: initialEmail,
      initialProfileImageUrl: initialProfileImageUrl,
      pickImageOverride: pickImageOverride,
      onSave: onSave,
    ),
  );
}

void showChangePasswordSheet(
  BuildContext context, {
  required ChangePasswordCallback onSubmit,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ChangePasswordSheet(onSubmit: onSubmit),
  );
}

void showReferralSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const ReferralSheet(),
  );
}

void showBillingProfileSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const BillingProfileSheet(),
  );
}

void showLogoutConfirmDialog(
  BuildContext context, {
  required VoidCallback onConfirm,
}) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return AppDialog(
        icon: Icons.logout_rounded,
        tone: AppDialogTone.destructive,
        title: 'Logout',
        message: 'Are you sure you want to logout from your account?',
        actions: [
          AppDialogAction(
            label: 'Cancel',
            onPressed: () => AppNavigator.pop(dialogContext),
          ),
          AppDialogAction(
            label: 'Logout',
            isPrimary: true,
            isDestructive: true,
            onPressed: () {
              AppNavigator.pop(dialogContext);
              onConfirm();
            },
          ),
        ],
      );
    },
  );
}
