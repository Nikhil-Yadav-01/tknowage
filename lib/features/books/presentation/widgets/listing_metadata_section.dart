import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';
import '../../domain/models/listing_form_data.dart';

/// Card wrapping all Swagger `AddBookRequest` metadata fields for listing a book.
class ListingMetadataSection extends StatelessWidget {
  final TextEditingController titleController;
  final TextEditingController authorController;
  final TextEditingController isbnController;
  final TextEditingController translatorController;
  final TextEditingController publisherController;
  final TextEditingController editionController;
  final TextEditingController languageController;
  final TextEditingController descriptionController;
  final List<BookCategoryOption> categories;
  final int? selectedCategoryId;
  final bool isLoadingCategories;
  final String? categoriesError;
  final ValueChanged<int?> onCategoryChanged;
  final VoidCallback onRetryCategories;

  const ListingMetadataSection({
    super.key,
    required this.titleController,
    required this.authorController,
    required this.isbnController,
    required this.translatorController,
    required this.publisherController,
    required this.editionController,
    required this.languageController,
    required this.descriptionController,
    required this.categories,
    required this.selectedCategoryId,
    required this.isLoadingCategories,
    required this.categoriesError,
    required this.onCategoryChanged,
    required this.onRetryCategories,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant.withAlpha(70)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Book Details',
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: titleController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Book Title *',
              prefixIcon: Icon(Icons.book_outlined),
            ),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Please enter book title'
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: authorController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Author Name *',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Please enter author name'
                : null,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: isbnController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'ISBN (Optional)',
                    prefixIcon: Icon(Icons.qr_code_2_rounded),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: editionController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Edition (Optional)',
                    prefixIcon: Icon(Icons.layers_outlined),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: publisherController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Publisher (Optional)',
                    prefixIcon: Icon(Icons.business_outlined),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: languageController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Language',
                    prefixIcon: Icon(Icons.translate_rounded),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: translatorController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Translator Name (Optional)',
              prefixIcon: Icon(Icons.record_voice_over_outlined),
            ),
          ),
          const SizedBox(height: 12),
          _buildCategoryField(colors),
          const SizedBox(height: 12),
          TextFormField(
            controller: descriptionController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Description & Notes *',
              hintText: 'Edition highlights, markings, or condition notes...',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Description cannot be empty.';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryField(ColorScheme colors) {
    if (isLoadingCategories) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: LinearProgressIndicator(minHeight: 3),
      );
    }
    if (categoriesError != null) {
      return Row(
        children: [
          Expanded(
            child: Text(
              categoriesError!,
              style: TextStyle(color: colors.error, fontSize: 12),
            ),
          ),
          TextButton(
            onPressed: onRetryCategories,
            child: const Text('Retry'),
          ),
        ],
      );
    }
    return DropdownButtonFormField<int>(
      initialValue: selectedCategoryId,
      decoration: const InputDecoration(
        labelText: 'Category *',
        prefixIcon: Icon(Icons.category_outlined),
      ),
      items: categories
          .map(
            (cat) => DropdownMenuItem<int>(
              value: cat.id,
              child: Text(cat.name),
            ),
          )
          .toList(),
      onChanged: onCategoryChanged,
      validator: (val) => val == null ? 'Please select a category' : null,
    );
  }
}
