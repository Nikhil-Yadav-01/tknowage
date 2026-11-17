import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/utils/context_extensions.dart';

class HomeSearchSection extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onVoiceTap;
  final VoidCallback onScanTap;

  const HomeSearchSection({
    super.key,
    required this.controller,
    required this.onSubmitted,
    required this.onVoiceTap,
    required this.onScanTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        height: 58,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(24),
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
            const SizedBox(width: 16),
            Icon(Icons.search_rounded, color: colors.outline),
            const SizedBox(width: 10),
            Expanded(
              child: Shortcuts(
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
                child: TextField(
                  controller: controller,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (value) {
                    if (value.trim().isNotEmpty) {
                      onSubmitted(value.trim());
                    }
                  },
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    filled: false,
                    hintText: 'Search by title, author, ISBN...',
                    hintStyle: TextStyle(color: colors.outline, fontSize: 15),
                  ),
                ),
              ),
            ),
            IconButton(
              onPressed: onVoiceTap,
              icon: Icon(Icons.mic_none_rounded, color: colors.outline),
            ),
            Container(width: 1, height: 25, color: colors.outlineVariant),
            IconButton(
              onPressed: onScanTap,
              icon: Icon(Icons.qr_code_scanner_rounded, color: colors.outline),
            ),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}
