import 'package:flutter/material.dart';

class Branding extends StatelessWidget {
  final Animation<double> fadeAnimation;

  const Branding({
    super.key,
    required this.fadeAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: fadeAnimation,
      child: const Column(
        children: [
          Text(
            'T9A',
            style: TextStyle(
              color: Colors.white,
              fontSize: 52,
              fontWeight: FontWeight.bold,
              letterSpacing: -1,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'TKNOWAGE',
            style: TextStyle(
              color: Colors.white70,
              letterSpacing: 8,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
