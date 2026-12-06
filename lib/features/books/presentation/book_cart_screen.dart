import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_network_images.dart';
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
import 'widgets/book_network_image.dart';
import 'widgets/cart_loading_skeleton.dart';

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

  void _handleQuantityChange(CartItem item, int delta) {
    final newQuantity = item.quantity + delta;
    ref
        .read(cartControllerProvider(_query).notifier)
        .updateQuantity(item.id, newQuantity);
  }

  void _handleRemoveItem(CartItem item) {
    ref.read(cartControllerProvider(_query).notifier).removeItem(item.id);
    context.showInfoSnackBar('Removed "${item.title}" from cart');
  }

  void _handleClearCart() {
    ref.read(cartControllerProvider(_query).notifier).clearCart();
    context.showInfoSnackBar('Cart cleared');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final cartState = ref.watch(cartControllerProvider(_query));
    final authUser = ref.watch(authSessionProvider).user;
    final canCheckout = VerificationPolicy.canCheckout(authUser);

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
                text:
                    '${AppStrings.proceedToCheckout} (${cart.formattedTotal})',
                onPressed: () {
                  if (!canCheckout) {
                    showVerificationRequiredDialog(
                      context,
                      user: authUser,
                      actionLabel: 'place an order',
                    );
                    return;
                  }
                  AppNavigator.toBookCheckout(
                    context,
                    bookTitle: cart.items.first.title,
                    total: cart.total,
                    isRental: cart.items.first.isRental,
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
                  const SizedBox(height: 20),
                  ...cart.items.map((item) => _buildCartItemCard(item)),
                  const SizedBox(height: 12),
                  if (!canCheckout && authUser != null)
                    VerificationRestrictionBanner(
                      user: authUser,
                      actionLabel: 'proceed to checkout',
                    ),
                  const SizedBox(height: 8),
                  _buildOrderSummaryCard(cart),
                ],
              );
            },
      ),
    );
  }

  Widget _buildCartItemCard(CartItem item) {
    final colors = context.colors;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: colors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.outlineVariant.withAlpha(80)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 54,
                    height: 72,
                    child: BookNetworkImage(
                      imageUrl: (item.coverImageUrl != null &&
                              item.coverImageUrl!.isNotEmpty)
                          ? item.coverImageUrl!
                          : AppNetworkImages.coverForTitle(item.title),
                      iconSize: 28,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.author,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: item.isRental
                              ? colors.secondaryContainer.withAlpha(50)
                              : colors.primaryContainer.withAlpha(50),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.typeLabel,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: item.isRental
                                ? colors.secondary
                                : colors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Remove',
                  onPressed: () => _handleRemoveItem(item),
                  icon: Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: colors.onSurfaceVariant.withAlpha(160),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  item.formattedItemTotal,
                  style: TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      iconSize: 20,
                      onPressed: () => _handleQuantityChange(item, -1),
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        '${item.quantity}',
                        style: TextStyle(
                          color: colors.onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    IconButton(
                      iconSize: 20,
                      onPressed: () => _handleQuantityChange(item, 1),
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummaryCard(CartFeedData cart) {
    final colors = context.colors;

    return Card(
      color: colors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.outlineVariant.withAlpha(80)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order Summary',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Subtotal (${cart.itemCount} ${cart.itemCount == 1 ? 'item' : 'items'})',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
                Text(
                  cart.formattedSubtotal,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Delivery Fee',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
                Text(
                  cart.formattedDeliveryFee,
                  style: TextStyle(
                    color: cart.deliveryFee == 0
                        ? colors.primary
                        : colors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Amount',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: colors.onSurface,
                  ),
                ),
                Text(
                  cart.formattedTotal,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: colors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

