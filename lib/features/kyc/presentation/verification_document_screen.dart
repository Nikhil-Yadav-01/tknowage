import 'package:flutter/material.dart';

import 'aadhaar_verification_screen.dart';
import 'passport_verification_screen.dart';

class VerificationDocumentScreen extends StatefulWidget {
  const VerificationDocumentScreen({super.key});

  @override
  State<VerificationDocumentScreen> createState() =>
      _VerificationDocumentScreenState();
}

class _VerificationDocumentScreenState
    extends State<VerificationDocumentScreen> {
  static const Color primary = Color(0xFF00658E);
  static const Color primaryLight = Color(0xFF35B6F6);
  static const Color background = Color(0xFFF6FAFF);
  static const Color dark = Color(0xFF171C20);
  static const Color muted = Color(0xFF3E4850);

  String? selectedDocument;

  static const List<_VerificationDocument> documents = [
    _VerificationDocument(
      title: 'Aadhaar Card',
      subtitle: 'Digital ID using 12-digit UIDAI number',
      icon: Icons.badge_outlined,
    ),
    _VerificationDocument(
      title: 'Passport',
      subtitle: 'International and national travel document',
      icon: Icons.public,
    ),
    _VerificationDocument(
      title: 'Voter ID',
      subtitle: 'Election Commission identification card',
      icon: Icons.how_to_vote_outlined,
    ),
    _VerificationDocument(
      title: 'Driving Licence',
      subtitle: 'RTO-issued vehicle operation permit',
      icon: Icons.directions_car_outlined,
    ),
    _VerificationDocument(
      title: 'PAN Card',
      subtitle: 'Permanent Account Number for tax identity',
      icon: Icons.credit_card_outlined,
    ),
  ];

  void _selectDocument(_VerificationDocument document) {
    setState(() => selectedDocument = document.title);

    if (document.title == 'Aadhaar Card') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const AadhaarVerificationScreen(),
        ),
      );
    } else if (document.title == 'Passport') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const PassportVerificationScreen(),
        ),
      );
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('${document.title} verification screen not connected'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back, color: primary),
        ),
        title: const Text(
          'T9A',
          style: TextStyle(color: primary, fontSize: 24, fontWeight: FontWeight.w800),
        ),
        centerTitle: true,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Color(0xFFE4E9EE),
              child: Icon(Icons.person_outline, color: primary),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
            children: [
              const Text(
                'Choose Verification Document',
                style: TextStyle(color: primary, fontSize: 27, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 9),
              const Text(
                'To secure your account and access premium T9A features, please provide a valid government-issued ID.',
                style: TextStyle(color: muted, fontSize: 14, height: 1.55),
              ),
              const SizedBox(height: 26),
              for (final document in documents) ...[
                _documentCard(document),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 12),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock_outline, color: muted, size: 15),
                  SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Your documents are handled securely',
                      style: TextStyle(color: muted, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _documentCard(_VerificationDocument document) {
    final selected = selectedDocument == document.title;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _selectDocument(document),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? primaryLight : const Color(0xFFE2EAF0),
              width: selected ? 1.5 : 1,
            ),
            boxShadow: const [
              BoxShadow(color: Color(0x09000000), blurRadius: 12, offset: Offset(0, 3)),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2F4FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(document.icon, color: primary, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      document.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: dark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      document.subtitle,
                      style: const TextStyle(fontSize: 11, height: 1.4, color: muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: selected ? primary : const Color(0xFF9DAAB4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VerificationDocument {
  final String title;
  final String subtitle;
  final IconData icon;

  const _VerificationDocument({
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}
