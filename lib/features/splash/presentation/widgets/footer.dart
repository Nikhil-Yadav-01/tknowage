import 'package:flutter/material.dart';

class Footer extends StatelessWidget {
  final Animation<double> fadeAnimation;

  const Footer({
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
            'Your Reading Journey Starts Here',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontStyle: FontStyle.italic,
            ),
          ),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Powered by ',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 13,
                ),
              ),
              Text(
                'TknowAge Ecosystem',
                style: TextStyle(
                  color: Color(0xFF35B6F6),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

