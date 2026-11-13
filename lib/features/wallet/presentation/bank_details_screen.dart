import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'bank_setup_screen.dart';
import 'payment_verification_screen.dart';

class BankDetailsScreen extends StatefulWidget {
  const BankDetailsScreen({super.key});
  @override
  State<BankDetailsScreen> createState() => _BankDetailsScreenState();
}

class _BankDetailsScreenState extends State<BankDetailsScreen> {
  final _form = GlobalKey<FormState>();
  final holder = TextEditingController();
  final ifsc = TextEditingController();
  final account = TextEditingController();
  final confirm = TextEditingController();
  String accountType = 'Savings';
  bool obscure = true;
  @override
  void dispose() { holder.dispose(); ifsc.dispose(); account.dispose(); confirm.dispose(); super.dispose(); }
  InputDecoration _decoration(String hint, {IconData? suffix}) => InputDecoration(hintText: hint, suffixIcon: suffix == null ? null : Icon(suffix, color: bankPrimary), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: bankSky, width: 2)), filled: true, fillColor: Colors.white, contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15));
  Widget _field(String label, TextEditingController c, String hint, {TextInputType? type, List<TextInputFormatter>? filters, bool hidden = false, String? Function(String?)? validate}) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(color: bankMuted, fontWeight: FontWeight.w600, fontSize: 13)), const SizedBox(height: 8), TextFormField(controller: c, keyboardType: type, inputFormatters: filters, obscureText: hidden, decoration: _decoration(hint), validator: validate ?? (v) => v == null || v.trim().isEmpty ? 'Required' : null)]);
  void _next() {
    if (!_form.currentState!.validate()) return;
    final a = account.text.trim();
    if (a != confirm.text.trim()) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account numbers do not match'))); return; }
    Navigator.push(context, MaterialPageRoute(builder: (_) => PaymentVerificationScreen(bankName: 'Bank account', accountLast4: a.substring(a.length - 4), accountType: accountType, accountHolder: holder.text.trim(), ifsc: ifsc.text.toUpperCase().trim())));
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: bankBg,
    appBar: AppBar(backgroundColor: bankBg, foregroundColor: bankPrimary, title: const Text('T9A', style: TextStyle(fontWeight: FontWeight.bold))),
    body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 600), child: Form(key: _form, child: ListView(padding: const EdgeInsets.fromLTRB(20, 18, 20, 32), children: [
      const Text('Bank Details', style: TextStyle(fontSize: 28, color: bankInk, fontWeight: FontWeight.bold)),
      const SizedBox(height: 4), const Text('Add your account for ₹ (INR) transactions and payouts.', style: TextStyle(color: bankMuted)), const SizedBox(height: 20),
      Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFFDDF1FF), border: Border.all(color: bankSky), borderRadius: BorderRadius.circular(12)), child: const Row(children: [Icon(Icons.verified_user, color: bankPrimary), SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Secure Verification', style: TextStyle(fontWeight: FontWeight.bold, color: bankPrimary)), SizedBox(height: 3), Text('Your banking information should be protected using encrypted transport and storage.', style: TextStyle(fontSize: 11, color: bankMuted))]))])),
      const SizedBox(height: 18),
      BankSection(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _field('Account Holder Name', holder, 'e.g. Alex Reader'), const SizedBox(height: 18),
        _field('IFSC Code', ifsc, 'e.g. SBIN0012345', filters: [FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')), LengthLimitingTextInputFormatter(11), UpperCaseTextFormatter()], validate: (v) => RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$').hasMatch((v ?? '').toUpperCase()) ? null : 'Enter a valid 11-character IFSC code'),
        const SizedBox(height: 18),
        _field('Account Number', account, 'Enter account number', type: TextInputType.number, filters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(18)], hidden: obscure, validate: (v) => RegExp(r'^\d{9,18}$').hasMatch(v ?? '') ? null : 'Enter a 9–18 digit account number'),
        Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => setState(() => obscure = !obscure), child: Text(obscure ? 'Show number' : 'Hide number'))),
        _field('Confirm Number', confirm, 'Re-enter account number', type: TextInputType.number, filters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(18)]),
        const SizedBox(height: 18),
        const Text('Account Type', style: TextStyle(color: bankMuted, fontWeight: FontWeight.w600)), const SizedBox(height: 8),
        Row(children: ['Savings', 'Current'].map((type) => Expanded(child: Padding(padding: const EdgeInsets.only(right: 8), child: OutlinedButton(onPressed: () => setState(() => accountType = type), style: OutlinedButton.styleFrom(backgroundColor: accountType == type ? const Color(0xFFE2F3FF) : Colors.white, side: BorderSide(color: accountType == type ? bankPrimary : bankOutline)), child: Text(type, style: const TextStyle(color: bankPrimary)))))).toList()),
        const SizedBox(height: 16), const Text('Bank Name / Branch', style: TextStyle(color: bankMuted, fontWeight: FontWeight.w600)), const SizedBox(height: 6), const Text('Will be retrieved from an IFSC lookup service once connected.', style: TextStyle(color: bankMuted, fontSize: 12)),
        const SizedBox(height: 20),
        const Text('Cancelled Cheque (Optional)', style: TextStyle(fontWeight: FontWeight.w600, color: bankMuted)), const SizedBox(height: 8),
        Container(width: double.infinity, padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: bankBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: bankOutline)), child: const Column(children: [Icon(Icons.cloud_upload_outlined, size: 35, color: bankPrimary), SizedBox(height: 8), Text('Optional upload • API integration pending', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: bankMuted))])),
        const SizedBox(height: 20), BankActionButton(text: 'Verify Account', icon: Icons.verified_outlined, onPressed: _next),
      ])),
      const SizedBox(height: 20), const Center(child: Text('Having trouble adding your account?', style: TextStyle(color: bankMuted))),
    ])))),
  );
}
class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) => newValue.copyWith(text: newValue.text.toUpperCase());
}
