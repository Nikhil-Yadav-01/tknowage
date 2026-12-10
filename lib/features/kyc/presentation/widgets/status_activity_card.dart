import 'package:material_ui/material_ui.dart';
import '../../../../core/utils/context_extensions.dart';

class StatusActivityCard extends StatelessWidget {
  final bool submissionConfirmed;

  const StatusActivityCard({super.key, required this.submissionConfirmed});

  Widget _activity(ColorScheme colors, String label, String value) => Padding(
    padding: const EdgeInsets.only(top: 14),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: colors.primary,
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final themeColors = context.appThemeColors;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: 0.35),
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: themeColors.badgeBackground,
                child: Icon(Icons.security, color: colors.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Secure & Encrypted',
                      style: TextStyle(
                        color: colors.onSurface,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'KYC data must be transmitted and stored '
                      'securely by your backend.',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 17),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Current Activity',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                      ),
                    ),
                  ),
                  CircleAvatar(
                    radius: 5,
                    backgroundColor: colors.primaryContainer,
                  ),
                ],
              ),
              _activity(
                colors,
                'ID Document',
                submissionConfirmed ? 'Processing' : 'Not submitted',
              ),
              _activity(
                colors,
                'Selfie Match',
                submissionConfirmed ? 'Pending' : 'Not verified',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
