import 'package:flutter/material.dart';

class RentalPlanCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool active;

  const RentalPlanCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 94,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.68),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: active
              ? const Color(0x5535B6F6)
              : const Color(0x80E0E8ED),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1400658E),
            blurRadius: 16,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: active
                ? const Color(0xFF35B6F6)
                : const Color(0xFF006494),
            size: 22,
          ),
          const Spacer(),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF171C20),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF3E4850),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
