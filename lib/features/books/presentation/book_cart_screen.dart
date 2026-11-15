import 'package:flutter/material.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/custom_button.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import 'book_checkout_screen.dart';

class BookCartScreen extends StatefulWidget {
  const BookCartScreen({
    super.key,
    required this.bookTitle,
    required this.price,
    this.isRental = false,
  });
  final String bookTitle;
  final double price;
  final bool isRental;

  @override
  State<BookCartScreen> createState() => _BookCartScreenState();
}

class _BookCartScreenState extends State<BookCartScreen> {
  int quantity = 1;
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return FullPageShell(
      title: 'My Cart',
      padding: const EdgeInsets.all(20),
      maxWidth: 700,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Review Your Books',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 26,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 20),
          Card(
            color: colors.surface,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Icon(
                    Icons.menu_book_rounded,
                    color: colors.primary,
                    size: 54,
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.bookTitle,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                            color: colors.onSurface,
                          ),
                        ),
                        Text(
                          widget.isRental ? 'Rental • per day' : 'Purchase',
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                        Text(
                          AppFormatters.rupee(widget.price),
                          style: TextStyle(
                            color: colors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: quantity > 1
                        ? () => setState(() => quantity--)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text(
                    '$quantity',
                    style: TextStyle(
                      color: colors.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => quantity++),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Card(
            color: colors.surface,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Subtotal',
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                      Text(
                        AppFormatters.rupee(widget.price * quantity),
                        style: TextStyle(color: colors.onSurface),
                      ),
                    ],
                  ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: colors.onSurface,
                        ),
                      ),
                      Text(
                        AppFormatters.rupee(widget.price * quantity),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: colors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomActionBar: CustomButton(
        text: AppStrings.proceedToCheckout,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BookCheckoutScreen(
              bookTitle: widget.bookTitle,
              total: widget.price * quantity,
              isRental: widget.isRental,
            ),
          ),
        ),
      ),
    );
  }
}
