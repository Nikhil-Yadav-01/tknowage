import 'package:flutter/material.dart';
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
    backgroundColor: const Color(0xFFF6FAFF),
    appBar: AppBar(title: const Text('My Cart'), backgroundColor: const Color(0xFFF6FAFF)),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Review Your Books', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 26)),
      const SizedBox(height: 20),
      Card(color: Colors.white, child: Padding(padding: const EdgeInsets.all(18), child: Row(children: [
        const Icon(Icons.menu_book_rounded, color: Color(0xFF00658E), size: 54),
        const SizedBox(width: 15),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.bookTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          Text(widget.isRental ? 'Rental • per day' : 'Purchase', style: const TextStyle(color: Color(0xFF3E4850))),
          Text('₹${widget.price.toStringAsFixed(0)}', style: const TextStyle(color: Color(0xFF00658E), fontWeight: FontWeight.bold)),
        ])),
        IconButton(onPressed: quantity > 1 ? () => setState(() => quantity--) : null, icon: const Icon(Icons.remove_circle_outline)),
        Text('$quantity'),
        IconButton(onPressed: () => setState(() => quantity++), icon: const Icon(Icons.add_circle_outline)),
      ]))),
      const SizedBox(height: 18),
      Card(color: Colors.white, child: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Subtotal'), Text('₹${(widget.price * quantity).toStringAsFixed(0)}')]),
        const Divider(),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Total', style: TextStyle(fontWeight: FontWeight.bold)), Text('₹${(widget.price * quantity).toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF00658E)))]),
      ]))),
    ]),
    bottomNavigationBar: SafeArea(child: Padding(padding: const EdgeInsets.all(20), child: SizedBox(height: 54, child: FilledButton(
      style: FilledButton.styleFrom(backgroundColor: const Color(0xFF00658E)),
      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookCheckoutScreen(bookTitle: widget.bookTitle, total: widget.price * quantity, isRental: widget.isRental))),
      child: const Text('Proceed to Checkout'),
    )))),
  );
}
