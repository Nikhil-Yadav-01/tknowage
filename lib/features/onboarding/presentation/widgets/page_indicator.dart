// lib/OnbordingScreen/widgets/page_indicator.dart

import 'package:flutter/material.dart';

class PageIndicator extends StatelessWidget {
  final int currentPage;
  final int pageCount;

  const PageIndicator({
    required this.currentPage,
    required this.pageCount,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Page ${currentPage + 1} of $pageCount',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List<Widget>.generate(
          pageCount,
              (index) => _IndicatorItem(
            isActive: index == currentPage,
          ),
        ),
      ),
    );
  }
}

class _IndicatorItem extends StatelessWidget {
  final bool isActive;

  const _IndicatorItem({
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      width: isActive ? 28 : 8,
      height: 8,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: isActive
            ? const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFF35B6F6),
            Color(0xFF00658E),
          ],
        )
            : null,
        color: isActive ? null : const Color(0xFFBDC8D1),
        boxShadow: isActive
            ? const [
          BoxShadow(
            color: Color(0x3335B6F6),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ]
            : null,
      ),
    );
  }
}