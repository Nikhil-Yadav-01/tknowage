import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_options.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/verification_required_dialog.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import '../../auth/domain/policies/verification_policy.dart';
import '../../auth/presentation/providers/auth_session_provider.dart';
import '../data/dto/book_dtos.dart';
import '../data/repositories/my_books_repository_provider.dart';
import '../domain/models/listing_form_data.dart';
import 'providers/my_books_controller.dart';
import 'widgets/listing_form_action_bar.dart';
import 'widgets/listing_form_sections.dart';
import 'widgets/listing_media_section.dart';
import 'widgets/listing_metadata_section.dart';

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
  final _isbnController = TextEditingController();
  final _translatorController = TextEditingController();
  final _publisherController = TextEditingController();
  final _languageController = TextEditingController(text: 'English');
  final _editionController = TextEditingController();
  final _priceController = TextEditingController();
  final _rentPriceController = TextEditingController();
  final _descriptionController = TextEditingController();

  List<BookCategoryOption> _categories = const [];
  List<ListingTypeOption> _listingTypes = const [];
  bool _isLoadingCategories = true;
  bool _isLoadingTypes = true;
  String? _categoriesError;
  String? _typesError;
  String? _mediaError;

  int? _selectedCategoryId;
  int? _selectedListingTypeId;
  String _selectedCondition = AppOptions.bookConditions.first;
  int _stockQuantity = 1;
  bool _isOnlineAvailable = true;
  bool _isPhysicalAvailable = true;
  double _latitude = 0.0;
  double _longitude = 0.0;
  String _locationLabel = 'Tap to choose pickup location';

  ListingImageUpload? _pickedCover;
  final List<ListingImageUpload> _pickedGallery = [];
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _loadListingTypes();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoadingCategories = true;
      _categoriesError = null;
    });
    try {
      final fetched =
          await ref.read(myBooksRepositoryProvider).getCategories();
      if (!mounted) return;
      setState(() {
        _categories = fetched;
        _selectedCategoryId = fetched.any((c) => c.id == _selectedCategoryId)
            ? _selectedCategoryId
            : (fetched.isNotEmpty ? fetched.first.id : null);
        _isLoadingCategories = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingCategories = false;
        _categoriesError = AppFailure.from(e).message;
      });
    }
  }

  Future<void> _loadListingTypes() async {
    setState(() {
      _isLoadingTypes = true;
      _typesError = null;
    });
    try {
      final fetched =
          await ref.read(myBooksRepositoryProvider).getListingTypes();
      if (!mounted) return;
      setState(() {
        _listingTypes = fetched;
        _selectedListingTypeId =
            fetched.any((t) => t.id == _selectedListingTypeId)
                ? _selectedListingTypeId
                : (fetched.any((t) => t.id == 3)
                    ? 3
                    : (fetched.isNotEmpty ? fetched.first.id : null));
        _isLoadingTypes = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingTypes = false;
        _typesError = AppFailure.from(e).message;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _isbnController.dispose();
    _translatorController.dispose();
    _publisherController.dispose();
    _languageController.dispose();
    _editionController.dispose();
    _priceController.dispose();
    _rentPriceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  ListingTypeOption? get _activeType {
    for (final t in _listingTypes) {
      if (t.id == _selectedListingTypeId) return t;
    }
    return null;
  }

  Future<void> _pickLocation() async {
    final hasSavedCoords =
        _latitude.abs() > 0.0001 || _longitude.abs() > 0.0001;
    final result = await AppNavigator.toConfirmLocation(
      context,
      initialAddress:
          hasSavedCoords && _locationLabel != 'Tap to choose pickup location'
              ? _locationLabel
              : null,
      initialLatitude: hasSavedCoords ? _latitude : null,
      initialLongitude: hasSavedCoords ? _longitude : null,
      isPickerMode: true,
    );
    if (result == null || !mounted) return;
    final lat = double.tryParse(result['latitude'] ?? '');
    final lon = double.tryParse(result['longitude'] ?? '');
    final address = result['address']?.trim() ?? '';
    setState(() {
      if (lat != null && lon != null) {
        _latitude = lat;
        _longitude = lon;
      }
      if (address.isNotEmpty) {
        _locationLabel = address;
      }
    });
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
    final activeType = _activeType;
    if (activeType == null) {
      context.showErrorSnackBar('Please select a listing type.');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final repo = ref.read(myBooksRepositoryProvider);
      final uploads = <ListingImageUpload>[
        ?_pickedCover,
        ..._pickedGallery,
      ];
      final uploadedUrls = uploads.isNotEmpty
          ? await repo.uploadBookImages(uploads)
          : const <String>[];

      final coverUrl = (_pickedCover != null && uploadedUrls.isNotEmpty)
          ? uploadedUrls.first
          : null;
      final galleryUrls = _pickedCover != null
          ? uploadedUrls.skip(1).toList()
          : uploadedUrls;

      final title = _titleController.text.trim();
      final author = _authorController.text.trim();
      final isbn = _isbnController.text.trim();
      final translator = _translatorController.text.trim();
      final publisher = _publisherController.text.trim();
      final language = _languageController.text.trim();
      final edition = _editionController.text.trim();
      final description = _descriptionController.text.trim();
      final price = double.tryParse(_priceController.text.trim()) ?? 0.0;
      final rentPerDay =
          double.tryParse(_rentPriceController.text.trim()) ?? 0.0;
      final selectedCategory = _categories
          .where((c) => c.id == _selectedCategoryId)
          .firstOrNull;

      final request = AddBookRequestDto(
        isbn: isbn.isNotEmpty ? isbn : null,
        title: title,
        author: author,
        translatorName: translator.isNotEmpty ? translator : null,
        publisher: publisher.isNotEmpty ? publisher : null,
        categoryId: _selectedCategoryId,
        categoryName: selectedCategory?.name,
        language: language.isNotEmpty ? language : null,
        edition: edition.isNotEmpty ? edition : null,
        coverImage: coverUrl,
        description: description.isNotEmpty ? description : null,
        price: activeType.allowsSale ? price : 0.0,
        rentPerDay: activeType.allowsRent ? rentPerDay : null,
        listingType: activeType.id,
        condition: _selectedCondition,
        isOnlineAvailable: _isOnlineAvailable,
        isPhysicalAvailable: _isPhysicalAvailable,
        latitude: _latitude,
        longitude: _longitude,
        stock: _stockQuantity,
        images: galleryUrls,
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
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      context.showErrorSnackBar(AppFailure.from(e).message);
    }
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
      bottomActionBar: ListingFormActionBar(
        label: 'Publish Listing',
        icon: Icons.publish_rounded,
        isSubmitting: _isSubmitting,
        enabled: _activeType != null && !_isLoadingCategories && !_isLoadingTypes,
        onPressed: _handleSubmit,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.primaryContainer.withAlpha(50),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.primary.withAlpha(50)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.auto_stories_rounded,
                    color: colors.primary,
                    size: 26,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Share your book for sale, rent, or free donation with nearby readers.',
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ListingMediaSection(
              existingCoverUrl: null,
              pickedCover: _pickedCover,
              existingGalleryUrls: const [],
              pickedGallery: _pickedGallery,
              errorText: _mediaError,
              enabled: !_isSubmitting,
              onCoverPicked: (u) => setState(() => _pickedCover = u),
              onCoverRemoved: () => setState(() => _pickedCover = null),
              onGalleryAdded: (u) => setState(() => _pickedGallery.add(u)),
              onExistingGalleryRemoved: (_) {},
              onPickedGalleryRemoved: (i) =>
                  setState(() => _pickedGallery.removeAt(i)),
              onError: (msg) => setState(() => _mediaError = msg),
            ),
            const SizedBox(height: 16),
            ListingMetadataSection(
              titleController: _titleController,
              authorController: _authorController,
              isbnController: _isbnController,
              translatorController: _translatorController,
              publisherController: _publisherController,
              editionController: _editionController,
              languageController: _languageController,
              descriptionController: _descriptionController,
              categories: _categories,
              selectedCategoryId: _selectedCategoryId,
              isLoadingCategories: _isLoadingCategories,
              categoriesError: _categoriesError,
              onCategoryChanged: (val) =>
                  setState(() => _selectedCategoryId = val),
              onRetryCategories: _loadCategories,
            ),
            const SizedBox(height: 16),
            if (_isLoadingTypes)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_typesError != null)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.errorContainer.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _typesError!,
                        style: TextStyle(color: colors.onErrorContainer),
                      ),
                    ),
                    TextButton(
                      onPressed: _loadListingTypes,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              )
            else
              ListingPricingSection(
                listingTypes: _listingTypes,
                selectedTypeId: _selectedListingTypeId,
                onTypeSelected: (id) =>
                    setState(() => _selectedListingTypeId = id),
                priceController: _priceController,
                rentController: _rentPriceController,
                selectedCondition: _selectedCondition,
                onConditionSelected: (c) =>
                    setState(() => _selectedCondition = c),
                stockQuantity: _stockQuantity,
                minStock: 1,
                onStockChanged: (s) => setState(() => _stockQuantity = s),
              ),
            const SizedBox(height: 16),
            ListingAvailabilitySection(
              isOnlineAvailable: _isOnlineAvailable,
              isPhysicalAvailable: _isPhysicalAvailable,
              locationLabel: _locationLabel,
              hasCoordinates:
                  _latitude.abs() > 0.0001 || _longitude.abs() > 0.0001,
              onOnlineChanged: (v) => setState(() => _isOnlineAvailable = v),
              onPhysicalChanged: (v) =>
                  setState(() => _isPhysicalAvailable = v),
              onPickLocation: _pickLocation,
            ),
          ],
        ),
      ),
    );
  }
}
