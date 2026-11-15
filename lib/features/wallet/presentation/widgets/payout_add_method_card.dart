import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class PayoutAddMethodCard extends StatelessWidget {
  final VoidCallback onTap;

  const PayoutAddMethodCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        height: 118,
        decoration: BoxDecoration(
          border: Border.all(color: colors.outlineVariant, width: 1.5),
          borderRadius: BorderRadius.circular(15),
          color: colors.surfaceContainerLow,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundColor: colors.secondaryContainer,
              child: Icon(Icons.add, color: colors.primary),
            ),
            const SizedBox(height: 10),
            Text(
              'ADD ANOTHER ACCOUNT',
              style: TextStyle(
                color: colors.primary,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
