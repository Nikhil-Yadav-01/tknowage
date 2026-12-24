import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/components/custom_button.dart';
import '../../../shared/presentation/components/empty_view.dart';
import '../../../shared/presentation/components/verification_required_dialog.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import '../../auth/domain/policies/verification_policy.dart';
import '../../auth/presentation/providers/auth_session_provider.dart';
import '../domain/models/cart_feed_data.dart';
import '../domain/models/cart_item.dart';
import 'providers/cart_controller.dart';
import 'widgets/cart_item_card.dart';
import 'widgets/cart_loading_skeleton.dart';
import 'widgets/cart_stock_banner.dart';

class BookCartScreen extends ConsumerStatefulWidget {
  const BookCartScreen({
    super.key,
    required this.bookTitle,
    required this.price,
    this.author = '',
    this.isRental = false,
  });

  final String bookTitle;
  final String author;
  final double price;
  final bool isRental;

  @override
  ConsumerState<BookCartScreen> createState() => _BookCartScreenState();
}

class _BookCartScreenState extends ConsumerState<BookCartScreen> {
  late CartInitialQuery _query;
  bool _redirectedGuest = false;

  @override
  void initState() {
    super.initState();
    _query = CartInitialQuery(
      bookTitle: widget.bookTitle,
      author: widget.author,
      price: widget.price,
      isRental: widget.isRental,
    );
  }

  @override
  void didUpdateWidget(covariant BookCartScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bookTitle != widget.bookTitle ||
        oldWidget.author != widget.author ||
        oldWidget.price != widget.price ||
        oldWidget.isRental != widget.isRental) {
      _query = CartInitialQuery(
        bookTitle: widget.bookTitle,
        author: widget.author,
        price: widget.price,
        isRental: widget.isRental,
      );
    }
  }

  Future<void> _handleRefresh() async {
    await ref.read(cartControllerProvider(_query).notifier).refresh();
  }

  Future<void> _handleQuantityChange(CartItem item, int delta) async {
    final notifier = ref.read(cartControllerProvider(_query).notifier);
    final ok = await notifier.updateQuantity(item.id, item.quantity + delta);
    if (!mounted || ok) return;
    final err = notifier.lastErrorMessage;
    if (err != null) {
      context.showErrorSnackBar(err);
    }
  }

  Future<void> _handleRentalDaysChange(CartItem item, int days) async {
    final notifier = ref.read(cartControllerProvider(_query).notifier);
    final ok = await notifier.updateRentalDays(item.id, days);
    if (!mounted) return;
    if (!ok) {
      context.showErrorSnackBar(
        notifier.lastErrorMessage ?? 'Failed to update rental duration',
      );
    }
  }

  Future<void> _handleRemoveItem(CartItem item) async {
    final notifier = ref.read(cartControllerProvider(_query).notifier);
    final ok = await notifier.removeItem(item.id);
    if (!mounted) return;
    if (ok) {
      context.showInfoSnackBar('Removed "${item.title}" from cart');
    } else {
      context.showErrorSnackBar(
        notifier.lastErrorMessage ?? 'Failed to remove item from cart',
      );
    }
  }

  Future<void> _handleClearCart() async {
    final notifier = ref.read(cartControllerProvider(_query).notifier);
    final ok = await notifier.clearCart();
    if (!mounted) return;
    if (ok) {
      context.showInfoSnackBar('Cart cleared');
    } else {
      context.showErrorSnackBar(
        notifier.lastErrorMessage ?? 'Failed to clear cart',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isGuest = ref.watch(
      authSessionProvider.select((session) => session.isGuestSession),
    );
    if (isGuest && !_redirectedGuest) {
      _redirectedGuest = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) AppNavigator.toLogin(context);
      });
    }

    final colors = context.colors;
    final cartState = ref.watch(cartControllerProvider(_query));
    final authUser = ref.watch(authSessionProvider).user;
    final hasRentalItem =
        cartState.valueOrNull?.items.any((i) => i.isRental) ?? false;
    final canCheckout = VerificationPolicy.canCheckout(
      authUser,
      isRental: hasRentalItem,
    );

    return FullPageShell(
      title: 'My Cart',
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      maxWidth: 720,
      onRefresh: _handleRefresh,
      actions: [
        cartState.maybeWhen(
          data: (cart) => cart.isNotEmpty
              ? IconButton(
                  tooltip: 'Clear Cart',
                  onPressed: _handleClearCart,
                  icon: Icon(
                    Icons.delete_sweep_outlined,
                    color: colors.onSurfaceVariant,
                  ),
                )
              : const SizedBox.shrink(),
          orElse: () => const SizedBox.shrink(),
        ),
      ],
      bottomActionBar: cartState.maybeWhen(
        data: (cart) => cart.isNotEmpty
            ? CustomButton(
                text: AppStrings.proceedToCheckout,
                isEnabled: !cart.hasStockIssue,
                onPressed: cart.hasStockIssue
                    ? null
                    : () {
                        final cartHasRental =
                            cart.items.any((i) => i.isRental);
                        if (!VerificationPolicy.canCheckout(
                          authUser,
                          isRental: cartHasRental,
                        )) {
                          showVerificationRequiredDialog(
                            context,
                            user: authUser,
                            actionLabel: 'rent a book',
                          );
                          return;
                        }
                        final summaryTitle = cart.items.length > 1
                            ? '${cart.items.first.title} + ${cart.items.length - 1} more'
                            : cart.items.first.title;
                        AppNavigator.toBookCheckout(
                          context,
                          bookTitle: summaryTitle,
                          total: cart.total,
                          isRental: cartHasRental,
                        );
                      },
              )
            : null,
        orElse: () => null,
      ),
      body: AsyncStateView<CartFeedData>(
        value: cartState,
        loading: const CartLoadingSkeleton(),
        onRetry: _handleRefresh,
        emptyChecker: (cart) => cart.isEmpty,
        empty: EmptyView(
          title: 'Your Cart is Empty',
          message:
              'There are no books in your cart. Explore our trending catalog to rent or buy.',
          action: CustomButton(
            text: 'Explore Books',
            width: 220,
            onPressed: () => AppNavigator.toExplore(context),
          ),
        ),
        builder: (cart) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Review Your Books',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                      color: colors.onSurface,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primary.withAlpha(25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${cart.itemCount} ${cart.itemCount == 1 ? 'item' : 'items'}',
                      style: TextStyle(
                        color: colors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              if (cart.hasStockIssue) ...[
                const SizedBox(height: 16),
                CartStockBanner(cart: cart),
              ],
              const SizedBox(height: 20),
              ...cart.items.map(
                (item) => CartItemCard(
                  item: item,
                  isUpdating: cart.isItemUpdating(item.id),
                  onQuantityChanged: (delta) =>
                      _handleQuantityChange(item, delta),
                  onRentalDaysChanged: (days) =>
                      _handleRentalDaysChange(item, days),
                  onRemove: () => _handleRemoveItem(item),
                ),
              ),
              const SizedBox(height: 12),
              if (!canCheckout && authUser != null)
                VerificationRestrictionBanner(
                  user: authUser,
                  actionLabel: 'rent a book',
                ),
            ],
          );
        },
      ),
    );
  }
}

