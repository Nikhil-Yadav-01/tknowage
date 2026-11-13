import 'package:flutter/material.dart';

class BookCheckoutScreen extends StatefulWidget {
  const BookCheckoutScreen({super.key, required this.bookTitle, required this.total, this.isRental = false});
  final String bookTitle;
  final double total;
  final bool isRental;
  @override
  State<BookCheckoutScreen> createState() => _BookCheckoutScreenState();
}

class _BookCheckoutScreenState extends State<BookCheckoutScreen> {
  final name = TextEditingController();
  final mobile = TextEditingController();
  final address = TextEditingController();
  final formKey = GlobalKey<FormState>();
  @override
  void dispose() { name.dispose(); mobile.dispose(); address.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF6FAFF),
    appBar: AppBar(title: const Text('Checkout'), backgroundColor: const Color(0xFFF6FAFF)),
    body: Form(key: formKey, child: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Delivery Details', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 16),
      TextFormField(controller: name, decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder()), validator: (v) => v == null || v.trim().isEmpty ? 'Enter your name' : null),
      const SizedBox(height: 12),
      TextFormField(controller: mobile, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Mobile Number', border: OutlineInputBorder()), validator: (v) => v == null || !RegExp(r'^\d{10}$').hasMatch(v.trim()) ? 'Enter 10-digit mobile number' : null),
      const SizedBox(height: 12),
      TextFormField(controller: address, maxLines: 3, decoration: const InputDecoration(labelText: 'Delivery Address', border: OutlineInputBorder()), validator: (v) => v == null || v.trim().isEmpty ? 'Enter delivery address' : null),
      const SizedBox(height: 20),
      Card(color: Colors.white, child: ListTile(title: Text(widget.bookTitle), subtitle: Text(widget.isRental ? 'Rental (daily rate)' : 'Buy'), trailing: Text('₹${widget.total.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold)))),
      const SizedBox(height: 14),
      const Text('Demo checkout only. No payment or order is submitted.', style: TextStyle(color: Color(0xFF3E4850))),
    ])),
    bottomNavigationBar: SafeArea(child: Padding(padding: const EdgeInsets.all(20), child: SizedBox(height: 54, child: FilledButton(
      style: FilledButton.styleFrom(backgroundColor: const Color(0xFF00658E)),
      onPressed: () { if (!formKey.currentState!.validate()) return; showDialog<void>(context: context, builder: (ctx) => AlertDialog(title: const Text('Checkout Details Ready'), content: const Text('The checkout form is valid. A real order needs payment and backend API integration.'), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))])); },
      child: const Text('Continue'),
    )))),
  );
}
