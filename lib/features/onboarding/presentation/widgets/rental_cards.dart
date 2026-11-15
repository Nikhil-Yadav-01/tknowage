import 'package:flutter/material.dart';
import 'package:tknowage/features/onboarding/presentation/widgets/rental_plan_card.dart';

class RentalCards extends StatelessWidget {
  const RentalCards({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: RentalPlanCard(
            icon: Icons.schedule_rounded,
            title: '7-Day Sprint',
            subtitle: 'Perfect for quick reads',
            active: true,
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: RentalPlanCard(
            icon: Icons.auto_stories_rounded,
            title: '30-Day Deep Dive',
            subtitle: 'Take your time',
          ),
        ),
      ],
    );
  }
}
