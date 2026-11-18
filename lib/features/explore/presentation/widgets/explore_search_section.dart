import 'package:flutter/material.dart';
import '../../../../shared/presentation/components/app_search_bar.dart';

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
    return AppSearchBar(
      controller: controller,
      onSubmitted: onSubmitted,
      onVoiceTap: onVoiceSearch,
      onFilterTap: onFilterPressed,
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 16),
      hintText: 'Search for titles, authors, or genres...',
    );
  }
}
