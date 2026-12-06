import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_options.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/verification_required_dialog.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import '../../auth/domain/policies/verification_policy.dart';
import '../../auth/presentation/providers/auth_session_provider.dart';
import '../data/dto/book_dtos.dart';
import '../data/repositories/my_books_repository_provider.dart';
import 'providers/my_books_controller.dart';

/// Screen allowing users to list physical or digital books for peer rental or sale.
class AddBookScreen extends ConsumerStatefulWidget {
  const AddBookScreen({super.key});

  @override
  ConsumerState<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends ConsumerState<AddBookScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _publisherController = TextEditingController();
  final _languageController = TextEditingController(text: 'English');
  final _editionController = TextEditingController();
  final _priceController = TextEditingController();
  final _rentPriceController = TextEditingController();
  final _descriptionController = TextEditingController();

  int _selectedListingType = 3; // 1 = Sale, 2 = Rent, 3 = Sale & Rent
  String _selectedCondition = 'Good'; // "New", "Like New", "Good", "Old"
  String _selectedCategory = AppOptions.bookListingCategories.first;
  List<String> _categories = AppOptions.bookListingCategories;
  int _stockQuantity = 1;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final fetched =
          await ref.read(myBooksRepositoryProvider).getBookCategories();
      if (!mounted || fetched.isEmpty) return;
      setState(() {
        _categories = fetched;
        if (!_categories.contains(_selectedCategory)) {
          _selectedCategory = _categories.first;
        }
      });
    } catch (_) {
      // Retain default category fallback.
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _publisherController.dispose();
    _languageController.dispose();
    _editionController.dispose();
    _priceController.dispose();
    _rentPriceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final authUser = ref.read(authSessionProvider).user;
    if (!VerificationPolicy.canListBook(authUser)) {
      await showVerificationRequiredDialog(
        context,
        user: authUser,
        actionLabel: 'list a book',
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final title = _titleController.text.trim();
    final author = _authorController.text.trim();
    final publisher = _publisherController.text.trim();
    final language = _languageController.text.trim();
    final edition = _editionController.text.trim();
    final description = _descriptionController.text.trim();
    final price = double.tryParse(_priceController.text.trim()) ?? 0.0;
    final rentPerDay = double.tryParse(_rentPriceController.text.trim()) ?? 0.0;

    final request = AddBookRequestDto(
      title: title,
      author: author,
      publisher: publisher.isNotEmpty ? publisher : null,
      language: language.isNotEmpty ? language : null,
      edition: edition.isNotEmpty ? edition : null,
      categoryName: _selectedCategory,
      description: description.isNotEmpty ? description : null,
      price: _selectedListingType == 2 ? 0.0 : price,
      rentPerDay: _selectedListingType == 1 ? null : rentPerDay,
      listingType: _selectedListingType,
      condition: _selectedCondition,
      latitude: 0.0,
      longitude: 0.0,
      stock: _stockQuantity,
    );

    final errorMessage = await ref
        .read(myBooksControllerProvider.notifier)
        .createListing(request);

    if (!mounted) return;

    if (errorMessage != null) {
      setState(() => _isSubmitting = false);
      context.showErrorSnackBar(errorMessage);
      return;
    }

    context.showSuccessSnackBar('"$title" listed successfully for readers!');
    AppNavigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return FullPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'List a Book for Readers',
      onBack: () => AppNavigator.pop(context),
      maxWidth: 720,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
      bottomActionBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: FilledButton(
            onPressed: _isSubmitting ? null : _handleSubmit,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: _isSubmitting
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'Publish Listing',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Info Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.primaryContainer.withAlpha(50),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: colors.primary.withAlpha(50),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.auto_stories_rounded, color: colors.primary, size: 28),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Share your book with the community and earn passive income whenever others rent or buy.',
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Book Basic Details
            Text(
              'Book Details',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Book Title *',
                prefixIcon: const Icon(Icons.book_outlined),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Please enter book title' : null,
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _authorController,
              decoration: InputDecoration(
                labelText: 'Author Name *',
                prefixIcon: const Icon(Icons.person_outline),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Please enter author name' : null,
            ),
            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _publisherController,
                    decoration: InputDecoration(
                      labelText: 'Publisher (Optional)',
                      prefixIcon: const Icon(Icons.business_outlined),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _languageController,
                    decoration: InputDecoration(
                      labelText: 'Language',
                      prefixIcon: const Icon(Icons.translate_rounded),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: InputDecoration(
                labelText: 'Category',
                prefixIcon: const Icon(Icons.category_outlined),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              items: _categories
                  .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedCategory = val);
              },
            ),
            const SizedBox(height: 24),

            // Listing Configuration
            Text(
              'Listing & Pricing',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 14),

            // Listing Type Chips
            Text(
              'Listing Type',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: colors.outline),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Rent Only'),
                  selected: _selectedListingType == 2,
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedListingType = 2);
                  },
                ),
                ChoiceChip(
                  label: const Text('Sale Only'),
                  selected: _selectedListingType == 1,
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedListingType = 1);
                  },
                ),
                ChoiceChip(
                  label: const Text('Both (Rent & Sale)'),
                  selected: _selectedListingType == 3,
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedListingType = 3);
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _priceController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Sale Price (₹) *',
                      prefixText: '₹ ',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (v) {
                      if (_selectedListingType != 2 &&
                          (v == null || double.tryParse(v.trim()) == null)) {
                        return 'Enter price';
                      }
                      return null;
                    },
                  ),
                ),
                if (_selectedListingType != 1) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _rentPriceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Rent / Day (₹) *',
                        prefixText: '₹ ',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (v) {
                        if (_selectedListingType != 1 &&
                            (v == null || double.tryParse(v.trim()) == null)) {
                          return 'Enter rent/day';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),

            // Book Condition
            Text(
              'Condition',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: colors.outline),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['New', 'Like New', 'Good', 'Old'].map((cond) {
                return ChoiceChip(
                  label: Text(cond),
                  selected: _selectedCondition == cond,
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedCondition = cond);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Stock Stepper
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Copies Available (Stock)',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: colors.outlineVariant),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: _stockQuantity > 1
                            ? () => setState(() => _stockQuantity--)
                            : null,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          '$_stockQuantity',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () => setState(() => _stockQuantity++),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Description
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Book Description & Highlights (Optional)',
                hintText: 'Describe physical condition, edition notes, or personal review...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
