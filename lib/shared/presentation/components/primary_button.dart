// lib/OnbordingScreen/widgets/primary_button.dart

import 'package:flutter/material.dart';
import '../../../core/design/app_gradients.dart';
import '../../../core/utils/context_extensions.dart';

class PrimaryButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final IconData icon;
  final bool isEnabled;

  const PrimaryButton({
    required this.text,
    required this.onPressed,
    this.icon = Icons.arrow_forward_rounded,
    this.isEnabled = true,
    super.key,
  });

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _isPressed = false;
  bool _isHovered = false;

  void _updatePressedState(bool value) {
    if (_isPressed == value) return;

    setState(() {
      _isPressed = value;
    });
  }

  void _updateHoverState(bool value) {
    if (_isHovered == value) return;

    setState(() {
      _isHovered = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final double scale = _isPressed ? 0.97 : 1;
    final double elevationOffset = _isHovered ? 12 : 8;

    return MouseRegion(
      cursor: widget.isEnabled
          ? SystemMouseCursors.click
          : SystemMouseCursors.forbidden,
      onEnter: (_) => _updateHoverState(true),
      onExit: (_) => _updateHoverState(false),
      child: AnimatedScale(
        scale: scale,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: widget.isEnabled
                ? AppGradients.primary
                : AppGradients.disabled,
            boxShadow: widget.isEnabled
                ? [
                    BoxShadow(
                      color: colors.primary.withValues(
                        alpha: _isHovered ? 0.32 : 0.22,
                      ),
                      blurRadius: _isHovered ? 24 : 18,
                      offset: Offset(0, elevationOffset),
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(30),
            child: InkWell(
              onTap: widget.isEnabled ? widget.onPressed : null,
              onTapDown: (_) => _updatePressedState(true),
              onTapUp: (_) => _updatePressedState(false),
              onTapCancel: () => _updatePressedState(false),
              borderRadius: BorderRadius.circular(30),
              splashColor: colors.onPrimary.withValues(alpha: 0.18),
              highlightColor: colors.onPrimary.withValues(alpha: 0.08),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      widget.text,
                      style: TextStyle(
                        color: colors.onPrimary,
                        fontSize: 16,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 10),
                    AnimatedSlide(
                      offset: _isHovered ? const Offset(0.15, 0) : Offset.zero,
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      child: Icon(
                        widget.icon,
                        color: colors.onPrimary,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
