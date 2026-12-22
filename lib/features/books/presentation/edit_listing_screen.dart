import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_options.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/app_cached_network_image.dart';
import '../../../shared/presentation/components/error_view.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import '../data/dto/book_dtos.dart';
import '../data/repositories/my_books_repository_provider.dart';
import '../domain/models/listed_book.dart';
import '../domain/models/listing_form_data.dart';
import 'providers/my_books_controller.dart';
import 'widgets/listing_form_action_bar.dart';
import 'widgets/listing_form_sections.dart';
import 'widgets/listing_media_section.dart';

/// Full-page editor for an existing [ListedBook] hydrated from live
/// `GET /api/books/details/{listingId}` and saved via `PUT /api/books/update-listing/{listingId}`.
class EditListingScreen extends ConsumerStatefulWidget {
  final ListedBook book;

  const EditListingScreen({super.key, required this.book});

  @override
  ConsumerState<EditListingScreen> createState() => _EditListingScreenState();
}

class _EditListingScreenState extends ConsumerState<EditListingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _priceController = TextEditingController();
  final _rentController = TextEditingController();
  final _descriptionController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  String? _loadError;
  String? _mediaError;

  ListingEditDraft? _draft;
  List<ListingTypeOption> _listingTypes = const [];
  int? _selectedTypeId;
  String _selectedCondition = AppOptions.bookConditions.first;
  int _stock = 1;
  bool _isOnlineAvailable = true;
  bool _isPhysicalAvailable = true;
  double _latitude = 0.0;
  double _longitude = 0.0;
  String _locationLabel = 'Tap to choose pickup location';

  String? _existingCoverUrl;
  ListingImageUpload? _pickedCover;
  List<String> _existingGalleryUrls = const [];
  final List<ListingImageUpload> _pickedGallery = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _priceController.dispose();
    _rentController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final repo = ref.read(myBooksRepositoryProvider);
      final results = await Future.wait([
        repo.getListingForEdit(widget.book),
        repo.getListingTypes(),
      ]);
      if (!mounted) return;
      final draft = results[0] as ListingEditDraft;
      final types = results[1] as List<ListingTypeOption>;
      _hydrate(draft, types);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = AppFailure.from(e).message;
      });
    }
  }

  void _hydrate(ListingEditDraft draft, List<ListingTypeOption> types) {
    _priceController.text =
        draft.price > 0 ? draft.price.toStringAsFixed(0) : '';
    _rentController.text =
        (draft.rentPerDay ?? 0) > 0 ? draft.rentPerDay!.toStringAsFixed(0) : '';
    _descriptionController.text = draft.description ?? '';

    final matchedTypeId = types.any((t) => t.id == draft.listingTypeId)
        ? draft.listingTypeId
        : (types.isNotEmpty ? types.first.id : draft.listingTypeId);

    setState(() {
      _draft = draft;
      _listingTypes = types;
      _selectedTypeId = matchedTypeId;
      _selectedCondition = draft.condition?.trim().isNotEmpty == true
          ? draft.condition!.trim()
          : AppOptions.bookConditions.first;
      _stock = draft.stock.clamp(0, 999);
      _isOnlineAvailable = draft.isOnlineAvailable;
      _isPhysicalAvailable = draft.isPhysicalAvailable;
      _latitude = draft.latitude;
      _longitude = draft.longitude;
      _locationLabel = draft.hasValidCoordinates
          ? (widget.book.location.trim().isNotEmpty
              ? widget.book.location.trim()
              : '${draft.latitude.toStringAsFixed(4)}, ${draft.longitude.toStringAsFixed(4)}')
          : 'Tap to choose pickup location';
      _existingCoverUrl = draft.coverImage;
      _existingGalleryUrls = List<String>.from(draft.images);
      _isLoading = false;
    });
  }

  ListingTypeOption? get _activeType {
    for (final t in _listingTypes) {
      if (t.id == _selectedTypeId) return t;
    }
    return null;
  }

  Future<void> _pickLocation() async {
    final hasSavedCoords =
        _latitude.abs() > 0.0001 || _longitude.abs() > 0.0001;
    final fallbackAddress = widget.book.location.trim();
    final result = await AppNavigator.toConfirmLocation(
      context,
      initialAddress: hasSavedCoords &&
              _locationLabel != 'Tap to choose pickup location'
          ? _locationLabel
          : (fallbackAddress.isNotEmpty ? fallbackAddress : null),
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

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final activeType = _activeType;
    if (activeType == null) return;

    setState(() => _isSaving = true);
    try {
      final repo = ref.read(myBooksRepositoryProvider);
      final uploads = <ListingImageUpload>[
        ?_pickedCover,
        ..._pickedGallery,
      ];
      final uploadedUrls = uploads.isNotEmpty
          ? await repo.uploadBookImages(uploads)
          : const <String>[];

      String? coverUrl = _existingCoverUrl;
      var galleryUrls = List<String>.from(_existingGalleryUrls);
      if (_pickedCover != null && uploadedUrls.isNotEmpty) {
        coverUrl = uploadedUrls.first;
        galleryUrls.addAll(uploadedUrls.skip(1));
      } else {
        galleryUrls.addAll(uploadedUrls);
      }

      final price = double.tryParse(_priceController.text.trim()) ?? 0.0;
      final rent = double.tryParse(_rentController.text.trim()) ?? 0.0;
      final description = _descriptionController.text.trim();

      final request = UpdateListingRequestDto(
        price: activeType.allowsSale ? price : 0.0,
        rentPerDay: activeType.allowsRent ? rent : null,
        listingTypeId: activeType.id,
        condition: _selectedCondition,
        isOnlineAvailable: _isOnlineAvailable,
        isPhysicalAvailable: _isPhysicalAvailable,
        latitude: _latitude,
        longitude: _longitude,
        stock: _stock,
        coverImage: (coverUrl != null && coverUrl.isNotEmpty) ? coverUrl : null,
        images: galleryUrls,
        description: description,
      );

      final error = await ref
          .read(myBooksControllerProvider.notifier)
          .updateListing(widget.book, request);
      if (!mounted) return;
      if (error != null) {
        setState(() => _isSaving = false);
        context.showErrorSnackBar(error);
        return;
      }
      AppNavigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      context.showErrorSnackBar(AppFailure.from(e).message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return FullPageShell(
      title: 'Edit Listing',
      onBack: () => AppNavigator.pop(context),
      maxWidth: 720,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      bottomActionBar: _isLoading || _loadError != null
          ? null
          : ListingFormActionBar(
              label: 'Save Changes',
              icon: Icons.save_outlined,
              isSubmitting: _isSaving,
              enabled: _activeType != null,
              onPressed: _save,
            ),
      body: _isLoading
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 64),
              child: Center(child: CircularProgressIndicator()),
            )
          : _loadError != null
              ? ErrorView(message: _loadError!, onRetry: _loadData)
              : Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ListingHeaderCard(book: widget.book, draft: _draft!),
                      const SizedBox(height: 16),
                      ListingMediaSection(
                        existingCoverUrl: _existingCoverUrl,
                        pickedCover: _pickedCover,
                        existingGalleryUrls: _existingGalleryUrls,
                        pickedGallery: _pickedGallery,
                        errorText: _mediaError,
                        enabled: !_isSaving,
                        onCoverPicked: (u) => setState(() => _pickedCover = u),
                        onCoverRemoved: () => setState(() {
                          _pickedCover = null;
                          _existingCoverUrl = null;
                        }),
                        onGalleryAdded: (u) =>
                            setState(() => _pickedGallery.add(u)),
                        onExistingGalleryRemoved: (i) =>
                            setState(() => _existingGalleryUrls.removeAt(i)),
                        onPickedGalleryRemoved: (i) =>
                            setState(() => _pickedGallery.removeAt(i)),
                        onError: (msg) => setState(() => _mediaError = msg),
                      ),
                      const SizedBox(height: 16),
                      ListingPricingSection(
                        listingTypes: _listingTypes,
                        selectedTypeId: _selectedTypeId,
                        onTypeSelected: (id) =>
                            setState(() => _selectedTypeId = id),
                        priceController: _priceController,
                        rentController: _rentController,
                        selectedCondition: _selectedCondition,
                        onConditionSelected: (c) =>
                            setState(() => _selectedCondition = c),
                        stockQuantity: _stock,
                        minStock: 0,
                        onStockChanged: (s) => setState(() => _stock = s),
                      ),
                      const SizedBox(height: 16),
                      ListingAvailabilitySection(
                        isOnlineAvailable: _isOnlineAvailable,
                        isPhysicalAvailable: _isPhysicalAvailable,
                        locationLabel: _locationLabel,
                        hasCoordinates: _latitude.abs() > 0.0001 ||
                            _longitude.abs() > 0.0001,
                        onOnlineChanged: (v) =>
                            setState(() => _isOnlineAvailable = v),
                        onPhysicalChanged: (v) =>
                            setState(() => _isPhysicalAvailable = v),
                        onPickLocation: _pickLocation,
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: colors.outlineVariant.withAlpha(70),
                          ),
                        ),
                        child: TextFormField(
                          controller: _descriptionController,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Description & Notes *',
                            hintText:
                                'Update condition details or edition notes...',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Description cannot be empty.';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}

class _ListingHeaderCard extends StatelessWidget {
  final ListedBook book;
  final ListingEditDraft draft;

  const _ListingHeaderCard({required this.book, required this.draft});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final rejected = book.type == ListingStatus.rejected;
    final reason = draft.rejectionReason?.trim() ?? '';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant.withAlpha(70)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 54,
                  height: 74,
                  child: AppCachedNetworkImage(
                    imageUrl: ApiEndpoints.resolveMediaUrl(
                      draft.coverImage ?? book.imageUrl,
                    ),
                    placeholderColor: colors.surfaceContainer,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      draft.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (draft.author.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        draft.author,
                        style: TextStyle(color: colors.outline, fontSize: 12),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: rejected
                            ? colors.errorContainer
                            : colors.primaryContainer.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        book.status.toUpperCase(),
                        style: TextStyle(
                          color: rejected
                              ? colors.onErrorContainer
                              : colors.primary,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (rejected && reason.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.errorContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Rejection reason: $reason',
                style: TextStyle(
                  color: colors.onErrorContainer,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
