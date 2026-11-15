import 'package:flutter/material.dart';

import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/kyc_step_shell.dart';
import 'aadhaar_verification_screen.dart';
import 'passport_verification_screen.dart';
import 'widgets/kyc_models.dart';
import 'widgets/verification_document_card.dart';

class VerificationDocumentScreen extends StatefulWidget {
  const VerificationDocumentScreen({super.key});

  @override
  State<VerificationDocumentScreen> createState() =>
      _VerificationDocumentScreenState();
}

class _VerificationDocumentScreenState
    extends State<VerificationDocumentScreen> {
  String? selectedDocument;

  static const List<VerificationDocumentItem> documents = [
    VerificationDocumentItem(
      title: 'Aadhaar Card',
      subtitle: 'Digital ID using 12-digit UIDAI number',
      icon: Icons.badge_outlined,
    ),
    VerificationDocumentItem(
      title: 'Passport',
      subtitle: 'International and national travel document',
      icon: Icons.public,
    ),
    VerificationDocumentItem(
      title: 'Voter ID',
      subtitle: 'Election Commission identification card',
      icon: Icons.how_to_vote_outlined,
    ),
    VerificationDocumentItem(
      title: 'Driving Licence',
      subtitle: 'RTO-issued vehicle operation permit',
      icon: Icons.directions_car_outlined,
    ),
    VerificationDocumentItem(
      title: 'PAN Card',
      subtitle: 'Permanent Account Number for tax identity',
      icon: Icons.credit_card_outlined,
    ),
  ];

  void _selectDocument(VerificationDocumentItem document) {
    setState(() => selectedDocument = document.title);

    if (document.title == 'Aadhaar Card') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AadhaarVerificationScreen()),
      );
    } else if (document.title == 'Passport') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PassportVerificationScreen()),
      );
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              '${document.title} verification screen not connected',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return KycStepShell(
      title: 'T9A',
      maxWidth: 500,
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
      stepTitle: 'Choose Verification Document',
      stepTitleAlign: TextAlign.left,
      stepSubtitle:
          'To secure your account and access premium T9A features, please provide a valid government-issued ID.',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final document in documents) ...[
            VerificationDocumentCard(
              document: document,
              isSelected: selectedDocument == document.title,
              onTap: () => _selectDocument(document),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.lock_outline,
                color: colors.onSurfaceVariant,
                size: 15,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Your documents are handled securely',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
