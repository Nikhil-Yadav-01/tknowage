import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/location/map_launcher.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/navigation/app_routes.dart';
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
import 'widgets/book_details_loading_skeleton.dart';
import 'widgets/book_details_models.dart';
import 'widgets/book_hero_section.dart';
import 'widgets/book_reviews_section.dart';

class BookDetailsScreen extends ConsumerStatefulWidget {
  const BookDetailsScreen({
    super.key,
    required this.listingId,
    required this.bookTitle,
    required this.author,
    this.buyPrice,
    this.rentPrice,
  });

  final int listingId;
  final String bookTitle;
  final String author;
  final double? buyPrice;
  final double? rentPrice;

  @override
  ConsumerState<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends ConsumerState<BookDetailsScreen> {
  bool _isAddingToCart = false;
  bool _isBuying = false;
  bool _isRenting = false;

  late BookDetailsQuery _query;

  @override
  void initState() {
    super.initState();
    _query = BookDetailsQuery(
      listingId: widget.listingId,
      bookTitle: widget.bookTitle,
      author: widget.author,
      buyPrice: widget.buyPrice,
      rentPrice: widget.rentPrice,
    );
  }

  @override
  void didUpdateWidget(covariant BookDetailsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.listingId != widget.listingId ||
        oldWidget.bookTitle != widget.bookTitle ||
        oldWidget.author != widget.author ||
        oldWidget.buyPrice != widget.buyPrice ||
        oldWidget.rentPrice != widget.rentPrice) {
      _query = BookDetailsQuery(
        listingId: widget.listingId,
        bookTitle: widget.bookTitle,
        author: widget.author,
        buyPrice: widget.buyPrice,
        rentPrice: widget.rentPrice,
      );
    }
  }

  Future<void> _handleAction({
    required BookAction action,
    required BookDetails book,
  }) async {
    final isAuthenticated = ref.read(authSessionProvider).isAuthenticated ||
        RouteGuards.sessionListenable.value.isAuthenticated;
    if (!isAuthenticated) {
      AppNavigator.toBookCart(
        context,
        bookTitle: book.title,
        price: action == BookAction.rent ? book.rentPrice : book.buyPrice,
        isRental: action == BookAction.rent,
      );
      return;
    }

    final bool loading;
    switch (action) {
      case BookAction.cart:
        loading = _isAddingToCart;
      case BookAction.buy:
        loading = _isBuying;
      case BookAction.rent:
        loading = _isRenting;
    }
    if (loading) return;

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

    try {
      await ref
          .read(bookDetailsControllerProvider(_query).notifier)
          .addToCart(isRental: action == BookAction.rent);
    } catch (_) {
      // In-flight error handled gracefully
    }

    if (!mounted) return;

    setState(() {
      switch (action) {
        case BookAction.cart:
          _isAddingToCart = false;
        case BookAction.buy:
          _isBuying = false;
        case BookAction.rent:
          _isRenting = false;
      }
    });

    if (!mounted) return;

    if (action == BookAction.cart) {
      context.showSuccessSnackBar('Added "${book.title}" to cart');
    }

    AppNavigator.toBookCart(
      context,
      bookTitle: book.title,
      price: action == BookAction.rent ? book.rentPrice : book.buyPrice,
      isRental: action == BookAction.rent,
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

    final shareUri = Uri.https('tknowage.in', AppRoutes.bookDetails, {
      'id': '$listingId',
      'title': title,
      if (author.isNotEmpty) 'author': author,
    });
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

    return FullPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'Book Details',
      onBack: _handleBack,
      onRefresh: _handleRefresh,
      actions: [
        IconButton(
          tooltip: 'Share book',
          onPressed: () => _handleShare(bookDetailsState.valueOrNull),
          icon: Icon(Icons.share_outlined, color: colors.primary),
        ),
      ],
      maxWidth: 1200,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      bottomActionBar: bookDetailsState.maybeWhen(
        data: (book) => BookActionButtons(
          buyPrice: book.buyPrice,
          rentPrice: book.rentPrice,
          securityDeposit: book.securityMoney,
          isRentable: book.isRentable,
          isPurchasable: book.isPurchasable,
          isAddingToCart: _isAddingToCart,
          isBuying: _isBuying,
          isRenting: _isRenting,
          onAction: (action) => _handleAction(action: action, book: book),
        ),
        orElse: () => null,
      ),
      body: AsyncStateView<BookDetails>(
        value: bookDetailsState,
        loading: const BookDetailsLoadingSkeleton(),
        onRetry: _handleRefresh,
        emptyChecker: (book) => book.id.isEmpty && book.title.isEmpty,
        builder: (book) {
          final availabilityItems = book.availabilityLocations
              .map((loc) => loc.toAvailabilityItem())
              .toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BookHeroSection(
                title: book.title,
                author: book.author,
                coverImageUrl: book.coverImageUrl,
              ),
              const SizedBox(height: 24),
              _buildDetailsLayout(book, availabilityItems),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDetailsLayout(
    BookDetails book,
    List<AvailabilityItem> availabilityItems,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth >= 850;

        if (!isDesktop) {
          return Column(
            children: [
              BookAboutCard(
                summary: book.summary,
                extraSummary: book.extraSummary,
                condition: book.condition,
                publisher: book.publisher,
                language: book.language,
                edition: book.edition,
                listingTypeName: book.listingTypeName,
                pages: book.pages,
              ),
              const SizedBox(height: 20),
              BookReviewsCard(
                reviews: book.reviews,
                onViewAllTap: () =>
                    context.showInfoSnackBar('Showing all reviews'),
              ),
              const SizedBox(height: 20),
              BookAvailabilityCard(
                items: availabilityItems,
                onDirectionsTap: _handleDirectionsTap,
                onMapTap: () => _openPickupMap(book, availabilityItems),
              ),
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
                  BookAboutCard(
                    summary: book.summary,
                    extraSummary: book.extraSummary,
                    condition: book.condition,
                    publisher: book.publisher,
                    language: book.language,
                    edition: book.edition,
                    listingTypeName: book.listingTypeName,
                    pages: book.pages,
                  ),
                  const SizedBox(height: 20),
                  BookReviewsCard(
                    reviews: book.reviews,
                    onViewAllTap: () =>
                        context.showInfoSnackBar('Showing all reviews'),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: BookAvailabilityCard(
                items: availabilityItems,
                onDirectionsTap: _handleDirectionsTap,
                onMapTap: () => _openPickupMap(book, availabilityItems),
              ),
            ),
          ],
        );
      },
    );
  }
}

