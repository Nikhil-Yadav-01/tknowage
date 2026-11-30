import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class HomeHeroBanner extends StatelessWidget {
  final VoidCallback onJoinClubTap;
  final String? subtitle;

  const HomeHeroBanner({
    super.key,
    required this.onJoinClubTap,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 182),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colors.primaryContainer, const Color(0xFF0873A8)],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x4000658E),
              blurRadius: 22,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -35,
              bottom: -45,
              child: Icon(
                Icons.menu_book_rounded,
                size: 175,
                color: Colors.white.withValues(alpha: 0.18),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  width: 245,
                  child: Text(
                    'Unlimited Reading',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: 245,
                  child: Text(
                    subtitle ??
                        'Flexible reading memberships tailored for every reader.',
                    style: const TextStyle(
                      color: Color(0xD9FFFFFF),
                      fontSize: 15,
                      height: 1.45,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: onJoinClubTap,
                  style: ElevatedButton.styleFrom(
                    foregroundColor: colors.primary,
                    backgroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 11,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'Join Club',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
