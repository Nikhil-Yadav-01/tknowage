import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_links.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/location/map_launcher.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/navigation/route_guards.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../core/utils/share_service.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/components/t9a_map_modal.dart';
import '../../../shared/presentation/components/t9a_map_view.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import '../../auth/presentation/providers/auth_session_provider.dart';
import 'providers/book_details_controller.dart';
import 'widgets/book_about_card.dart';
import 'widgets/book_action_buttons.dart';
import 'widgets/book_availability_section.dart';
import 'widgets/book_content_card.dart';
import 'widgets/book_details_loading_skeleton.dart';
import 'widgets/book_details_models.dart';
import 'widgets/book_hero_section.dart';
import 'widgets/book_order_options_card.dart';
import 'widgets/book_reviews_section.dart';
import 'widgets/write_review_bottom_sheet.dart';

class BookDetailsScreen extends ConsumerStatefulWidget {
  const BookDetailsScreen({
    super.key,
    required this.listingId,
    required this.bookTitle,
    required this.author,
    this.buyPrice,
    this.rentPrice,
    this.coverImageUrl,
    this.listingTypeId,
    this.condition,
    this.securityMoney,
    this.categoryName,
  });

  final int listingId;
  final String bookTitle;
  final String author;
  final double? buyPrice;
  final double? rentPrice;
  final String? coverImageUrl;
  final int? listingTypeId;
  final String? condition;
  final double? securityMoney;
  final String? categoryName;

  @override
  ConsumerState<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends ConsumerState<BookDetailsScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _inlineActionsKey = GlobalKey();
  bool _showCompactBottomBar = false;
  bool _visibilityCheckScheduled = false;

  bool _isAddingToCart = false;
  bool _isBuying = false;
  bool _isRenting = false;
  bool? _userSelectedRental;
  int _rentDays = 7;
  int _quantity = 1;

  late BookDetailsQuery _query;

  @override
  void initState() {
    super.initState();
    _query = _buildQuery();
    _scrollController.addListener(_scheduleInlineVisibilityCheck);
    _scheduleInlineVisibilityCheck();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scheduleInlineVisibilityCheck);
    _scrollController.dispose();
    super.dispose();
  }

  void _scheduleInlineVisibilityCheck() {
    if (_visibilityCheckScheduled || !mounted) return;
    _visibilityCheckScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _visibilityCheckScheduled = false;
      _updateInlineVisibility();
    });
  }

  void _updateInlineVisibility() {
    if (!mounted || !_scrollController.hasClients) return;
    final inlineCtx = _inlineActionsKey.currentContext;
    final viewportCtx = _scrollController.position.context.notificationContext;
    if (inlineCtx == null || viewportCtx == null) {
      if (_showCompactBottomBar) setState(() => _showCompactBottomBar = false);
      return;
    }
    final inlineBox = inlineCtx.findRenderObject() as RenderBox?;
    final viewportBox = viewportCtx.findRenderObject() as RenderBox?;
    if (inlineBox == null ||
        viewportBox == null ||
        !inlineBox.attached ||
        !viewportBox.attached) {
      return;
    }
    final top = inlineBox.localToGlobal(Offset.zero, ancestor: viewportBox).dy;
    final bottom = top + inlineBox.size.height;
    final bool scrolledPastInline = bottom <= 24;
    if (scrolledPastInline != _showCompactBottomBar) {
      setState(() => _showCompactBottomBar = scrolledPastInline);
    }
  }

  BookDetailsQuery _buildQuery() => BookDetailsQuery(
        listingId: widget.listingId,
        bookTitle: widget.bookTitle,
        author: widget.author,
        buyPrice: widget.buyPrice,
        rentPrice: widget.rentPrice,
        coverImageUrl: widget.coverImageUrl,
        listingTypeId: widget.listingTypeId,
        condition: widget.condition,
        securityMoney: widget.securityMoney,
        categoryName: widget.categoryName,
      );

  @override
  void didUpdateWidget(covariant BookDetailsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.listingId != widget.listingId ||
        oldWidget.bookTitle != widget.bookTitle ||
        oldWidget.author != widget.author ||
        oldWidget.buyPrice != widget.buyPrice ||
        oldWidget.rentPrice != widget.rentPrice ||
        oldWidget.coverImageUrl != widget.coverImageUrl ||
        oldWidget.listingTypeId != widget.listingTypeId ||
        oldWidget.condition != widget.condition ||
        oldWidget.securityMoney != widget.securityMoney ||
        oldWidget.categoryName != widget.categoryName) {
      _query = _buildQuery();
      _userSelectedRental = null;
      _rentDays = 7;
      _quantity = 1;
      _showCompactBottomBar = false;
      _scheduleInlineVisibilityCheck();
    }
  }

  bool get _isAuthenticatedUser =>
      ref.read(authSessionProvider).isAuthenticated ||
      RouteGuards.sessionListenable.value.isAuthenticated;

  bool _effectiveIsRental(BookDetails book) {
    if (!book.isRentable) return false;
    if (!book.isPurchasable) return true;
    return _userSelectedRental ?? false;
  }

  int _effectiveQuantity(BookDetails book) {
    if (book.stockQuantity <= 0) return 1;
    return _quantity.clamp(1, book.stockQuantity);
  }

  Future<void> _handleAction({
    required BookAction action,
    required BookDetails book,
  }) async {
    if (!book.isInStock) {
      context.showWarningSnackBar('This listing is currently out of stock.');
      return;
    }

    final bool rentalMode = switch (action) {
      BookAction.buy => false,
      BookAction.rent => true,
      BookAction.cart => _effectiveIsRental(book),
    };
    final int qty = _effectiveQuantity(book);
    final double unitPrice = rentalMode ? book.rentPrice : book.buyPrice;

    if (!_isAuthenticatedUser) {
      AppNavigator.toBookCart(
        context,
        bookTitle: book.title,
        price: unitPrice,
        isRental: rentalMode,
      );
      return;
    }

    final bool busy = _isAddingToCart || _isBuying || _isRenting;
    if (busy) return;

    setState(() {
      switch (action) {
        case BookAction.cart:
          _isAddingToCart = true;
        case BookAction.buy:
          _isBuying = true;
        case BookAction.rent:
          _isRenting = true;
      }
    });

    late final bool added;
    try {
      added = await ref
          .read(bookDetailsControllerProvider(_query).notifier)
          .addToCart(
            isRental: rentalMode,
            quantity: qty,
            rentDays: _rentDays,
          );
    } catch (error) {
      if (!mounted) return;
      _clearActionSpinners();
      context.showErrorSnackBar(AppFailure.from(error).message);
      return;
    }

    if (!mounted) return;
    _clearActionSpinners();

    if (action == BookAction.cart) {
      if (added) {
        final modeText = rentalMode ? 'Rent ($_rentDays d)' : 'Purchase';
        context.showSuccessSnackBar(
          'Added "${book.title}" ($modeText × $qty) to cart',
        );
      } else {
        context.showInfoSnackBar(
          'This item is already in your cart. Adjust quantity inside Cart.',
          actionLabel: 'View Cart',
          onAction: () => AppNavigator.toBookCart(
            context,
            bookTitle: book.title,
            price: unitPrice,
            isRental: rentalMode,
          ),
        );
      }
      return;
    }

    AppNavigator.toBookCart(
      context,
      bookTitle: book.title,
      price: unitPrice,
      isRental: rentalMode,
    );
  }

  void _clearActionSpinners() {
    setState(() {
      _isAddingToCart = false;
      _isBuying = false;
      _isRenting = false;
    });
  }

  Future<void> _handleFavoriteToggle(BookDetails book) async {
    if (!_isAuthenticatedUser) {
      context.showInfoSnackBar('Please log in to save books to your wishlist.');
      return;
    }
    final errorMessage = await ref
        .read(bookDetailsControllerProvider(_query).notifier)
        .toggleFavorite();
    if (!mounted) return;
    if (errorMessage != null) {
      context.showErrorSnackBar(errorMessage);
    }
  }

  void _handleWriteReview(BookDetails book) {
    if (!_isAuthenticatedUser) {
      context.showInfoSnackBar('Please log in to write a review.');
      return;
    }
    showWriteReviewBottomSheet(
      context,
      bookTitle: book.title,
      bookId: book.bookId ?? book.listingId,
      onSubmitAsync: (rating, comment) => ref
          .read(bookDetailsControllerProvider(_query).notifier)
          .submitReview(rating: rating, comment: comment),
    );
  }

  void _handleBack() {
    AppNavigator.maybePop(context);
  }

  Future<void> _handleShare(BookDetails? book) async {
    final title =
        (book != null && book.title.trim().isNotEmpty)
            ? book.title.trim()
            : widget.bookTitle.trim();
    final author =
        (book != null && book.author.trim().isNotEmpty)
            ? book.author.trim()
            : widget.author.trim();
    final listingId = book?.listingId ?? widget.listingId;

    if (title.isEmpty) {
      context.showWarningSnackBar('Book details are still loading.');
      return;
    }

    final shareUri = AppLinks.bookInfoUrl(listingId);
    final priceParts = <String>[
      if (book != null && book.isRentable && book.rentPrice > 0)
        'Rent ${book.formattedRentPrice}',
      if (book != null && book.isPurchasable && book.buyPrice > 0)
        'Buy ${book.formattedBuyPrice}',
    ];
    final byline = author.isNotEmpty ? ' by $author' : '';
    final pricing = priceParts.isNotEmpty ? ' (${priceParts.join(' | ')})' : '';
    final shareText = 'Check out "$title"$byline on T9A$pricing\n$shareUri';

    final outcome = await ref.read(shareServiceProvider).shareText(
          text: shareText,
          subject: '$title on T9A',
        );
    if (!mounted) return;

    switch (outcome) {
      case ShareOutcome.shared:
      case ShareOutcome.dismissed:
        break;
      case ShareOutcome.copiedToClipboard:
        context.showInfoSnackBar('Book link copied to clipboard');
      case ShareOutcome.unavailable:
        context.showErrorSnackBar('Unable to share on this device');
    }
  }

  Future<void> _handleRefresh() async {
    await ref.read(bookDetailsControllerProvider(_query).notifier).refresh();
  }

  void _openPickupMap(BookDetails book, List<AvailabilityItem> items) {
    final withCoords = items.where((i) => i.hasCoordinates).toList();
    final List<T9AMapMarker> markers;
    final double centerLat;
    final double centerLng;

    if (withCoords.isNotEmpty) {
      centerLat = withCoords.first.latitude!;
      centerLng = withCoords.first.longitude!;
      markers = withCoords
          .map(
            (i) => T9AMapMarker(
              latitude: i.latitude!,
              longitude: i.longitude!,
              label: i.name,
              icon: i.icon,
            ),
          )
          .toList();
    } else if (book.hasCoordinates) {
      centerLat = book.latitude!;
      centerLng = book.longitude!;
      markers = [
        T9AMapMarker(
          latitude: centerLat,
          longitude: centerLng,
          label: book.title,
        ),
      ];
    } else {
      context.showWarningSnackBar(
        'Location coordinates are unavailable for this listing.',
      );
      return;
    }

    showT9AInteractiveMapSheet(
      context,
      title: 'Pickup Locations — ${book.title}',
      latitude: centerLat,
      longitude: centerLng,
      markers: markers,
    );
  }

  Future<void> _handleDirectionsTap(AvailabilityItem item) {
    return openDirectionsWithFeedback(
      context,
      ref.read(mapLauncherProvider),
      latitude: item.latitude,
      longitude: item.longitude,
      placeName: item.name,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bookDetailsState = ref.watch(bookDetailsControllerProvider(_query));
    final currentBook = bookDetailsState.valueOrNull;

    return FullPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'Book Details',
      onBack: _handleBack,
      onRefresh: _handleRefresh,
      scrollController: _scrollController,
      animateBottomBar: true,
      actions: [
        if (currentBook != null && currentBook.title.isNotEmpty)
          IconButton(
            tooltip: currentBook.isFavorite
                ? 'Remove from wishlist'
                : 'Add to wishlist',
            onPressed: () => _handleFavoriteToggle(currentBook),
            icon: Icon(
              currentBook.isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: currentBook.isFavorite ? colors.error : colors.primary,
            ),
          ),
        IconButton(
          tooltip: 'Share book',
          onPressed: () => _handleShare(currentBook),
          icon: Icon(Icons.share_outlined, color: colors.primary),
        ),
      ],
      maxWidth: 1200,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      bottomActionBar: _showCompactBottomBar
          ? bookDetailsState.maybeWhen(
              data: (book) {
                if (book.id.isEmpty && book.title.isEmpty) return null;
                return _buildActionButtons(
                  book,
                  BookActionLayoutMode.compactIcons,
                );
              },
              orElse: () => null,
            )
          : null,
      body: AsyncStateView<BookDetails>(
        value: bookDetailsState,
        loading: const BookDetailsLoadingSkeleton(),
        onRetry: _handleRefresh,
        emptyChecker: (book) => book.id.isEmpty && book.title.isEmpty,
        builder: (book) {
          final availabilityItems = book.availabilityLocations
              .map((loc) => loc.toAvailabilityItem())
              .toList();
          _scheduleInlineVisibilityCheck();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BookHeroSection(
                title: book.title,
                author: book.author,
                coverImageUrl: book.coverImageUrl,
                images: book.images,
                category: book.category,
                rating: book.rating,
                reviewsCount: book.reviewsCount,
                reviewsRequireAuth: book.reviewsRequireAuth,
                vendor: book.vendor,
                listingTypeName: book.listingTypeName,
                isInStock: book.isInStock,
              ),
              const SizedBox(height: 20),
              BookOrderOptionsCard(
                book: book,
                isRental: _effectiveIsRental(book),
                quantity: _effectiveQuantity(book),
                rentDays: _rentDays,
                onModeChanged: (rental) =>
                    setState(() => _userSelectedRental = rental),
                onQuantityChanged: (qty) => setState(() => _quantity = qty),
                onRentDaysChanged: (days) => setState(() => _rentDays = days),
              ),
              const SizedBox(height: 16),
              KeyedSubtree(
                key: _inlineActionsKey,
                child: BookContentCard(
                  child: _buildActionButtons(
                    book,
                    BookActionLayoutMode.inline,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _buildDetailsLayout(book, availabilityItems),
            ],
          );
        },
      ),
    );
  }

  Widget _buildActionButtons(
    BookDetails book,
    BookActionLayoutMode layoutMode,
  ) {
    return BookActionButtons(
      buyPrice: book.buyPrice,
      rentPrice: book.rentPrice,
      securityDeposit: book.securityMoney,
      isRentable: book.isRentable,
      isPurchasable: book.isPurchasable,
      isInStock: book.isInStock,
      selectedIsRental: _effectiveIsRental(book),
      quantity: _effectiveQuantity(book),
      rentDays: _rentDays,
      isAddingToCart: _isAddingToCart,
      isBuying: _isBuying,
      isRenting: _isRenting,
      layoutMode: layoutMode,
      onAction: (action) => _handleAction(action: action, book: book),
    );
  }

  Widget _buildDetailsLayout(
    BookDetails book,
    List<AvailabilityItem> availabilityItems,
  ) {
    final aboutCard = BookAboutCard(
      summary: book.summary,
      extraSummary: book.extraSummary,
      vendor: book.vendor,
      condition: book.condition,
      publisher: book.publisher,
      language: book.language,
      edition: book.edition,
      listingTypeName: book.listingTypeName,
      publishedDate: book.publishedDate,
      pages: book.pages,
      stockQuantity: book.stockQuantity,
      isPhysicalAvailable: book.isPhysicalAvailable,
      isOnlineAvailable: book.isOnlineAvailable,
      securityMoney: book.securityMoney,
    );

    final reviewsCard = BookReviewsCard(
      reviews: book.reviews,
      reviewsRequireAuth: book.reviewsRequireAuth,
      onWriteReviewTap: () => _handleWriteReview(book),
    );

    final availabilityCard = BookAvailabilityCard(
      items: availabilityItems,
      fallbackLatitude: book.latitude,
      fallbackLongitude: book.longitude,
      fallbackLocationLabel: book.vendor.isNotEmpty
          ? '${book.vendor} (Seller Location)'
          : 'Listing Pickup Location',
      isPhysicalAvailable: book.isPhysicalAvailable,
      isOnlineAvailable: book.isOnlineAvailable,
      onDirectionsTap: _handleDirectionsTap,
      onMapTap: () => _openPickupMap(book, availabilityItems),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth >= 850;

        if (!isDesktop) {
          return Column(
            children: [
              aboutCard,
              const SizedBox(height: 20),
              reviewsCard,
              const SizedBox(height: 20),
              availabilityCard,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Column(
                children: [
                  aboutCard,
                  const SizedBox(height: 20),
                  reviewsCard,
                ],
              ),
            ),
            const SizedBox(width: 24),
            Expanded(child: availabilityCard),
          ],
        );
      },
    );
  }
}

