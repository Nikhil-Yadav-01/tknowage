// lib/BookDetailsScreen/screens/book_details_screen.dart

import 'package:flutter/material.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import 'book_cart_screen.dart';
import 'widgets/book_about_card.dart';
import 'widgets/book_action_buttons.dart';
import 'widgets/book_availability_section.dart';
import 'widgets/book_details_models.dart';
import 'widgets/book_hero_section.dart';
import 'widgets/book_reviews_section.dart';

class BookDetailsScreen extends StatefulWidget {
  const BookDetailsScreen({
    super.key,
    this.bookTitle = 'Atomic Habits',
    this.author = 'James Clear',
    this.buyPrice = 349,
    this.rentPrice = 15,
  });
  final String bookTitle;
  final String author;
  final double buyPrice;
  final double rentPrice;

  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  bool _isAddingToCart = false;
  bool _isBuying = false;
  bool _isRenting = false;

  final List<AvailabilityItem> _availabilityItems = const [
    AvailabilityItem(
      name: 'Blue Tokai',
      distance: '0.8 km away',
      icon: Icons.local_cafe_outlined,
    ),
    AvailabilityItem(
      name: 'Third Wave Coffee',
      distance: '1.2 km away',
      icon: Icons.coffee_outlined,
    ),
  ];

  Future<void> _handleAction({required BookAction action}) async {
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

    await Future<void>.delayed(const Duration(milliseconds: 900));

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
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookCartScreen(
          bookTitle: widget.bookTitle,
          price: action == BookAction.rent ? widget.rentPrice : widget.buyPrice,
          isRental: action == BookAction.rent,
        ),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _handleBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  void _handleShare() {
    _showMessage('Share integration pending');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return FullPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'Book Details',
      onBack: _handleBack,
      actions: [
        IconButton(
          onPressed: _handleShare,
          icon: Icon(Icons.share_outlined, color: colors.primary),
        ),
      ],
      maxWidth: 1200,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      bottomActionBar: BookActionButtons(
        buyPrice: widget.buyPrice,
        rentPrice: widget.rentPrice,
        isAddingToCart: _isAddingToCart,
        isBuying: _isBuying,
        isRenting: _isRenting,
        onAction: (action) => _handleAction(action: action),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BookHeroSection(title: widget.bookTitle, author: widget.author),
          const SizedBox(height: 24),
          _buildDetailsLayout(),
        ],
      ),
    );
  }

  Widget _buildDetailsLayout() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth >= 850;

        if (!isDesktop) {
          return Column(
            children: [
              const BookAboutCard(),
              const SizedBox(height: 20),
              BookReviewsCard(
                onSeeAllTap: () => _showMessage('Showing all reviews'),
              ),
              const SizedBox(height: 20),
              BookAvailabilityCard(
                items: _availabilityItems,
                onDirectionsTap: (item) {
                  _showMessage('Opening directions for ${item.name}');
                },
                onMapTap: () => _showMessage('Opening map'),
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
                  const BookAboutCard(),
                  const SizedBox(height: 20),
                  BookReviewsCard(
                    onSeeAllTap: () => _showMessage('Showing all reviews'),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: BookAvailabilityCard(
                items: _availabilityItems,
                onDirectionsTap: (item) {
                  _showMessage('Opening directions for ${item.name}');
                },
                onMapTap: () => _showMessage('Opening map'),
              ),
            ),
          ],
        );
      },
    );
  }
}
