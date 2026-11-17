import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/design/app_radii.dart';
import '../../../core/utils/context_extensions.dart';

/// Centralized T9A Form Input Field matching the true design across Auth,
/// Profile, Checkout, and KYC screens.
class CustomTextField extends StatelessWidget {
  final String? label;
  final String? hintText;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool obscureText;
  final TextInputType keyboardType;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? prefixIcon;
  final IconData? prefixIconData;
  final Widget? suffixIcon;
  final Color? fillColor;
  final double borderRadius;
  final int maxLines;
  final bool readOnly;

  const CustomTextField({
    super.key,
    this.label,
    this.hintText,
    this.controller,
    this.focusNode,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.textInputAction,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.prefixIcon,
    this.prefixIconData,
    this.suffixIcon,
    this.fillColor,
    this.borderRadius = AppRadii.r14,
    this.maxLines = 1,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final effectiveFillColor = fillColor ?? colors.surface;
    final radius = BorderRadius.circular(borderRadius);

    Widget? effectivePrefix;
    if (prefixIcon != null) {
      effectivePrefix = prefixIcon;
    } else if (prefixIconData != null) {
      effectivePrefix = Icon(prefixIconData, color: colors.onSurfaceVariant);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              label!,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
        Shortcuts(
          shortcuts: const <ShortcutActivator, Intent>{
            SingleActivator(LogicalKeyboardKey.pageDown):
                DoNothingAndStopPropagationIntent(),
            SingleActivator(LogicalKeyboardKey.pageUp):
                DoNothingAndStopPropagationIntent(),
            SingleActivator(LogicalKeyboardKey.numpad3):
                DoNothingAndStopPropagationIntent(),
            SingleActivator(LogicalKeyboardKey.numpad9):
                DoNothingAndStopPropagationIntent(),
          },
          child: TextFormField(
            controller: controller,
            focusNode: focusNode,
            obscureText: obscureText,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            validator: validator,
            onChanged: onChanged,
            onFieldSubmitted: onSubmitted,
            maxLines: maxLines,
            readOnly: readOnly,
            style: TextStyle(color: colors.onSurface, fontSize: 16),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: TextStyle(color: colors.outline),
              prefixIcon: effectivePrefix,
              suffixIcon: suffixIcon,
              filled: true,
              fillColor: effectiveFillColor,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 17,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: radius,
                borderSide: BorderSide(color: colors.outlineVariant),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: radius,
                borderSide: BorderSide(color: colors.primary, width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: radius,
                borderSide: BorderSide(color: colors.error, width: 1.5),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: radius,
                borderSide: BorderSide(color: colors.error, width: 2),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
