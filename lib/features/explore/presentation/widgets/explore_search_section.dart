import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class ExploreSearchSection extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onVoiceSearch;
  final VoidCallback onFilterPressed;

  const ExploreSearchSection({
    super.key,
    required this.controller,
    required this.onSubmitted,
    required this.onVoiceSearch,
    required this.onFilterPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 16),
      child: Container(
        height: 58,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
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
              child: TextField(
                controller: controller,
                textInputAction: TextInputAction.search,
                onSubmitted: (value) {
                  final String query = value.trim();
                  if (query.isEmpty) return;
                  onSubmitted(query);
                },
                decoration: InputDecoration(
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  filled: false,
                  hintText: 'Search for titles, authors, or genres...',
                  hintStyle: TextStyle(color: colors.outline, fontSize: 14),
                ),
              ),
            ),
            IconButton(
              onPressed: onVoiceSearch,
              icon: Icon(Icons.mic_none_rounded, color: colors.primary),
            ),
            Container(width: 1, height: 25, color: colors.outlineVariant),
            IconButton(
              onPressed: onFilterPressed,
              icon: Icon(Icons.tune_rounded, color: colors.primary),
            ),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}
