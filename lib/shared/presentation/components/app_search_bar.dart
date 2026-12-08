import 'package:flutter/material.dart';
import '../../../core/utils/context_extensions.dart';
import 'custom_text_field.dart';

/// Centralized modern search bar capsule used across Home, Explore, and Search flows.
///
/// Composes [CustomTextField.borderless] inside a 58px rounded container with
/// leading search icon, optional clear button, and flexible trailing action slots
/// (voice search, barcode scan, filter sheet).
class AppSearchBar extends StatefulWidget {
  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onCleared;
  final VoidCallback? onVoiceTap;
  final VoidCallback? onScanTap;
  final VoidCallback? onFilterTap;
  final List<Widget>? trailingActions;
  final EdgeInsetsGeometry? padding;
  final double height;
  final double borderRadius;
  final bool readOnly;
  final VoidCallback? onTap;
  final bool showClearButton;
  final bool showLeadingIcon;
  final bool autofocus;

  const AppSearchBar({
    super.key,
    this.controller,
    this.hintText = 'Search books, authors, genres...',
    this.onSubmitted,
    this.onChanged,
    this.onCleared,
    this.onVoiceTap,
    this.onScanTap,
    this.onFilterTap,
    this.trailingActions,
    this.padding,
    this.height = 58,
    this.borderRadius = 20,
    this.readOnly = false,
    this.onTap,
    this.showClearButton = true,
    this.showLeadingIcon = true,
    this.autofocus = false,
  });

  @override
  State<AppSearchBar> createState() => _AppSearchBarState();
}

class _AppSearchBarState extends State<AppSearchBar> {
  late final TextEditingController _internalController;
  bool _ownsController = false;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _internalController = widget.controller!;
    } else {
      _internalController = TextEditingController();
      _ownsController = true;
    }

    _hasText = _internalController.text.isNotEmpty;
    _internalController.addListener(_handleTextChange);
  }

  @override
  void didUpdateWidget(covariant AppSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      try {
        oldWidget.controller?.removeListener(_handleTextChange);
      } catch (_) {}
      if (widget.controller != null) {
        if (_ownsController) {
          _internalController.dispose();
          _ownsController = false;
        }
        _internalController = widget.controller!;
      }
      _internalController.addListener(_handleTextChange);
      _hasText = _internalController.text.isNotEmpty;
    }
  }

  @override
  void dispose() {
    try {
      _internalController.removeListener(_handleTextChange);
    } catch (_) {}
    if (_ownsController) {
      _internalController.dispose();
    }
    super.dispose();
  }

  void _handleTextChange() {
    if (!mounted) return;
    final hasText = _internalController.text.isNotEmpty;
    if (_hasText != hasText) {
      setState(() {
        _hasText = hasText;
      });
    }
  }

  void _clearText() {
    _internalController.clear();
    widget.onChanged?.call('');
    widget.onCleared?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final searchBarContent = Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(color: colors.outlineVariant),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          if (widget.showLeadingIcon) ...[
            const SizedBox(width: 16),
            Icon(Icons.search_rounded, color: colors.outline, size: 22),
            const SizedBox(width: 10),
          ] else
            const SizedBox(width: 16),
          Expanded(
            child: IgnorePointer(
              ignoring: widget.readOnly && widget.onTap != null,
              child: CustomTextField.borderless(
                controller: _internalController,
                hintText: widget.hintText,
                readOnly: widget.readOnly,
                textInputAction: TextInputAction.search,
                onChanged: widget.onChanged,
                onSubmitted: (value) {
                  final trimmed = value.trim();
                  if (trimmed.isNotEmpty) {
                    widget.onSubmitted?.call(trimmed);
                  }
                },
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                ),
                hintStyle: TextStyle(
                  color: colors.outline,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
          if (widget.showClearButton && _hasText)
            IconButton(
              tooltip: 'Clear search',
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              icon: Icon(Icons.close_rounded, size: 19, color: colors.outline),
              onPressed: _clearText,
            ),
          if (widget.trailingActions != null)
            ...widget.trailingActions!
          else ...[
            if (widget.onVoiceTap != null)
              IconButton(
                tooltip: 'Voice search',
                onPressed: widget.onVoiceTap,
                icon: Icon(Icons.mic_none_rounded, color: colors.primary),
              ),
            if (widget.onVoiceTap != null &&
                (widget.onScanTap != null || widget.onFilterTap != null))
              Container(width: 1, height: 25, color: colors.outlineVariant),
            if (widget.onScanTap != null)
              IconButton(
                onPressed: widget.onScanTap,
                icon:
                    Icon(Icons.qr_code_scanner_rounded, color: colors.outline),
              ),
            if (widget.onFilterTap != null)
              IconButton(
                onPressed: widget.onFilterTap,
                icon: Icon(Icons.tune_rounded, color: colors.primary),
              ),
          ],
          const SizedBox(width: 4),
        ],
      ),
    );

    final wrappedContent = widget.onTap != null
        ? GestureDetector(
            onTap: widget.onTap,
            behavior: HitTestBehavior.opaque,
            child: searchBarContent,
          )
        : searchBarContent;

    if (widget.padding != null) {
      return Padding(
        padding: widget.padding!,
        child: wrappedContent,
      );
    }

    return wrappedContent;
  }
}
