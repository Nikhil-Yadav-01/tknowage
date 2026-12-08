import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/presentation/components/app_search_bar.dart';
import 'search_models.dart';

class SearchResultsHeader extends StatelessWidget {
  final TextEditingController searchController;
  final VoidCallback onBack;
  final VoidCallback? onFilterPressed;
  final VoidCallback onSearchSubmit;
  final VoidCallback onSearchClear;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback? onVoiceTap;
  final List<SearchFilterChipData> activeFilters;
  final ValueChanged<SearchFilterChipData> onFilterRemoved;

  const SearchResultsHeader({
    super.key,
    required this.searchController,
    required this.onBack,
    this.onFilterPressed,
    required this.onSearchSubmit,
    required this.onSearchClear,
    required this.onSearchChanged,
    this.onVoiceTap,
    required this.activeFilters,
    required this.onFilterRemoved,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Material(
      color: colors.surface.withValues(alpha: 0.96),
      elevation: 1,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
            child: Row(
              children: [
                IconButton(
                  onPressed: onBack,
                  icon: Icon(Icons.arrow_back_rounded, color: colors.onSurface),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: AppSearchBar(
                    controller: searchController,
                    height: 48,
                    borderRadius: 14,
                    hintText: 'Search books, authors or ISBN',
                    onChanged: onSearchChanged,
                    onCleared: onSearchClear,
                    onSubmitted: (_) => onSearchSubmit(),
                    onVoiceTap: onVoiceTap,
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  onPressed: onFilterPressed,
                  style: IconButton.styleFrom(
                    backgroundColor: colors.surfaceContainer,
                    foregroundColor: colors.onSurfaceVariant,
                    side: BorderSide(
                      color: colors.outlineVariant.withValues(alpha: 0.4),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  icon: const Icon(Icons.tune_rounded),
                ),
              ],
            ),
          ),
          if (activeFilters.isNotEmpty)
            SizedBox(
              height: 50,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
                scrollDirection: Axis.horizontal,
                itemCount: activeFilters.length,
                separatorBuilder: (context, index) {
                  return const SizedBox(width: 8);
                },
                itemBuilder: (context, index) {
                  final SearchFilterChipData filter = activeFilters[index];

                  return InputChip(
                    label: Text(filter.label),
                    onDeleted: () => onFilterRemoved(filter),
                    deleteIcon: const Icon(Icons.close_rounded, size: 16),
                    backgroundColor: colors.secondaryContainer.withValues(
                      alpha: 0.18,
                    ),
                    side: BorderSide(color: colors.secondaryContainer),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    labelStyle: TextStyle(
                      color: colors.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                    deleteIconColor: colors.primary,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
