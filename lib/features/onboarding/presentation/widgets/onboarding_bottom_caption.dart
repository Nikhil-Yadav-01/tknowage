import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class OnboardingBottomCaption extends StatelessWidget {
  final int currentPage;

  const OnboardingBottomCaption({super.key, required this.currentPage});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    String? text;
    IconData? icon;

    if (currentPage == 2) {
      text = '42 caf\u00E9s near you in London';
      icon = Icons.location_on_outlined;
    }

    if (currentPage == 3) {
      text = 'Available in 12 cities across the UK';
      icon = Icons.info_outline_rounded;
    }

    if (text == null || icon == null) {
      return const SizedBox(key: ValueKey<String>('empty-caption'), height: 52);
    }

    return SizedBox(
      key: ValueKey<int>(currentPage),
      height: 52,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 14, color: colors.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
