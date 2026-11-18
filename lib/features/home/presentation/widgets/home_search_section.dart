import 'package:flutter/material.dart';
import '../../../../shared/presentation/components/app_search_bar.dart';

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
    return AppSearchBar(
      controller: controller,
      onSubmitted: onSubmitted,
      onVoiceTap: onVoiceTap,
      onScanTap: onScanTap,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      hintText: 'Search by title, author, ISBN...',
    );
  }
}
