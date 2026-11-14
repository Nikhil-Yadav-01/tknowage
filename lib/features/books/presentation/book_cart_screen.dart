import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../shared/presentation/components/custom_button.dart';
import '../../../shared/presentation/components/screen_app_bar.dart';
import 'book_checkout_screen.dart';

class BookCartScreen extends StatefulWidget {
  const BookCartScreen({super.key, required this.bookTitle, required this.price, this.isRental = false});
  final String bookTitle;
  final double price;
  final bool isRental;

  @override
  State<BookCartScreen> createState() => _BookCartScreenState();
}

class _BookCartScreenState extends State<BookCartScreen> {
  int quantity = 1;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.backgroundLight,
    appBar: const ScreenAppBar(title: 'My Cart'),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Review Your Books', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 26, color: AppColors.darkText)),
      const SizedBox(height: 20),
      Card(color: Colors.white, child: Padding(padding: const EdgeInsets.all(18), child: Row(children: [
        const Icon(Icons.menu_book_rounded, color: AppColors.primary, size: 54),
        const SizedBox(width: 15),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.bookTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: AppColors.darkText)),
          Text(widget.isRental ? 'Rental • per day' : 'Purchase', style: const TextStyle(color: AppColors.bodyText)),
          Text(AppFormatters.rupee(widget.price), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
        ])),
        IconButton(onPressed: quantity > 1 ? () => setState(() => quantity--) : null, icon: const Icon(Icons.remove_circle_outline)),
        Text('$quantity'),
        IconButton(onPressed: () => setState(() => quantity++), icon: const Icon(Icons.add_circle_outline)),
      ]))),
      const SizedBox(height: 18),
      Card(color: Colors.white, child: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Subtotal'), Text(AppFormatters.rupee(widget.price * quantity))]),
        const Divider(),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Total', style: TextStyle(fontWeight: FontWeight.bold)), Text(AppFormatters.rupee(widget.price * quantity), style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary))]),
      ]))),
    ]),
    bottomNavigationBar: SafeArea(child: Padding(padding: const EdgeInsets.all(20), child: CustomButton(
      text: AppStrings.proceedToCheckout,
      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookCheckoutScreen(bookTitle: widget.bookTitle, total: widget.price * quantity, isRental: widget.isRental))),
    ))),
  );
}
