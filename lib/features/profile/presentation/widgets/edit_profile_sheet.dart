import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/permissions/camera_permission_service.dart';
import '../../../../core/utils/app_validators.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../domain/models/profile_image_upload.dart';
import 'profile_avatar_picker.dart';
import 'profile_dialogs.dart';
import 'profile_sheet_container.dart';

typedef EditProfileSaveCallback = FutureOr<void> Function(
  String name,
  String email, {
  ProfileImageUpload? imageUpload,
  bool removeProfileImage,
});

/// Bottom sheet allowing the user to update profile photo, full name, and email.
class EditProfileSheet extends StatefulWidget {
  final String initialName;
  final String initialEmail;
  final String initialProfileImageUrl;
  final EditProfileSaveCallback onSave;
  final Future<ProfileImageUpload?> Function()? pickImageOverride;
  final Future<ProfileImageUpload?> Function()? pickCameraImageOverride;
  final Future<ProfileImageUpload?> Function()? pickGalleryImageOverride;
  final CameraPermissionService? cameraPermissionService;

  const EditProfileSheet({
    super.key,
    this.initialName = '',
    this.initialEmail = '',
    this.initialProfileImageUrl = '',
    required this.onSave,
    this.pickImageOverride,
    this.pickCameraImageOverride,
    this.pickGalleryImageOverride,
    this.cameraPermissionService,
  });

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  static const int _maxBytes = 5 * 1024 * 1024;
  static const List<String> _allowedExt = ['jpg', 'jpeg', 'png', 'webp', 'gif'];

  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.initialName);
  late final _emailController = TextEditingController(text: widget.initialEmail);
  ProfileImageUpload? _pickedImage;
  bool _removePhoto = false;
  bool _isSaving = false;
  String? _photoError;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  CameraPermissionService _resolveCameraPermissionService() {
    if (widget.cameraPermissionService != null) {
      return widget.cameraPermissionService!;
    }
    try {
      return ProviderScope.containerOf(
        context,
        listen: false,
      ).read(cameraPermissionServiceProvider);
    } catch (_) {
      return const PermissionHandlerCameraPermissionService();
    }
  }

  Future<void> _pickPhoto({required bool fromCamera}) async {
    setState(() => _photoError = null);
    try {
      ProfileImageUpload? upload;
      if (fromCamera) {
        final permissionService = _resolveCameraPermissionService();
        var status = await permissionService.checkStatus();
        if (status == CameraPermissionStatus.denied) {
          status = await permissionService.requestPermission();
        }
        if (!mounted) return;
        if (status == CameraPermissionStatus.permanentlyDenied ||
            status == CameraPermissionStatus.restricted) {
          showProfileCameraPermissionDialog(
            context,
            permissionService: permissionService,
          );
          setState(
            () => _photoError =
                'Camera permission is disabled. Enable it in Settings.',
          );
          return;
        }
        if (status != CameraPermissionStatus.granted) {
          setState(
            () => _photoError =
                'Camera permission is required to take a profile photo.',
          );
          return;
        }
        upload = widget.pickCameraImageOverride != null
            ? await widget.pickCameraImageOverride!()
            : await _captureFromCamera();
      } else {
        final override =
            widget.pickGalleryImageOverride ?? widget.pickImageOverride;
        upload = override != null ? await override() : await _pickFromGallery();
      }
      if (!mounted || upload == null) return;
      _validateAndApplyUpload(upload);
    } catch (_) {
      if (mounted) {
        setState(
          () => _photoError = fromCamera
              ? 'Unable to capture photo from camera.'
              : 'Unable to pick image from gallery.',
        );
      }
    }
  }

  void _validateAndApplyUpload(ProfileImageUpload upload) {
    if (upload.bytes.isEmpty) {
      setState(() => _photoError = 'Selected image file is empty.');
      return;
    }
    if (upload.bytes.length > _maxBytes) {
      setState(() => _photoError = 'Image size must be 5 MB or smaller.');
      return;
    }
    final ext = _extensionOf(upload.fileName);
    if (ext != null && !_allowedExt.contains(ext)) {
      setState(() => _photoError = 'Please choose a JPG, PNG, or WEBP photo.');
      return;
    }
    setState(() {
      _pickedImage = upload;
      _removePhoto = false;
    });
  }

  Future<ProfileImageUpload?> _captureFromCamera() async {
    final XFile? file = await ImagePicker().pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.front,
      imageQuality: 85,
      maxWidth: 1600,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    final name = file.name.trim().isNotEmpty ? file.name : 'profile_camera.jpg';
    return ProfileImageUpload(bytes: bytes, fileName: name);
  }

  Future<ProfileImageUpload?> _pickFromGallery() async {
    final PlatformFile? file = await FilePicker.pickFile(
      type: FileType.image,
      compressionQuality: 85,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    return ProfileImageUpload(bytes: bytes, fileName: file.name);
  }

  String? _extensionOf(String name) {
    final idx = name.lastIndexOf('.');
    if (idx < 0 || idx >= name.length - 1) return null;
    return name.substring(idx + 1).toLowerCase();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);
    try {
      await widget.onSave(
        _nameController.text.trim(),
        _emailController.text.trim(),
        imageUpload: _pickedImage,
        removeProfileImage: _removePhoto && _pickedImage == null,
      );
      if (mounted) AppNavigator.pop(context);
    } catch (_) {
      if (mounted) setState(() => _isSaving = false);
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
            Text('Edit Profile',
                style: TextStyle(color: colors.onSurface, fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            Center(
              child: ProfileAvatarPicker(
                pickedBytes: _pickedImage?.bytes,
                initialImageUrl: widget.initialProfileImageUrl,
                removed: _removePhoto,
                busy: _isSaving,
                errorText: _photoError,
                onTakePhoto: () => _pickPhoto(fromCamera: true),
                onPickFromGallery: () => _pickPhoto(fromCamera: false),
                onRemovePhoto: () => setState(() {
                  _pickedImage = null;
                  _removePhoto = true;
                  _photoError = null;
                }),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              validator: (v) => AppValidators.required(v, 'Enter your full name'),
              decoration: _fieldDecoration(colors, 'Full Name', Icons.person_outline_rounded),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              validator: AppValidators.email,
              decoration: _fieldDecoration(colors, 'Email Address', Icons.email_outlined),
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
                    : const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(ColorScheme colors, String label, IconData icon) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: colors.surfaceContainerLow,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      );
}
