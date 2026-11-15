import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class CafeDetailsView extends StatelessWidget {
  final bool isVisible;

  const CafeDetailsView({required this.isVisible, super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AnimatedCrossFade(
      duration: const Duration(milliseconds: 220),
      crossFadeState: isVisible
          ? CrossFadeState.showFirst
          : CrossFadeState.showSecond,
      firstChild: Padding(
        padding: const EdgeInsets.only(top: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: double.infinity,
                height: 132,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.network(
                        'https://lh3.googleusercontent.com/aida-public/AB6AXuBFQHkziO0ojFemacHTozLRkvfUwm_6NLzJ926oAfd595dnyrePifsrd8muzVABFWQaH5xIlMLnwDQS7vF-pJbZQZcJBK-rB_QjpHuSPBQRAywcQLpAtF4zkEyoVZkTxkdB7iZT0W_zQOQI4PtGcuywET6CG_GLQMaMJQivyO0UZZdd7Kpj0XFdDREVVRwztaC4CDLsmha2uGEa4GgWQI9P9lmog-H0eyjGf-cu1-WaPQLuywNQNSR2qg',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return ColoredBox(
                            color: colors.surfaceContainerHigh,
                            child: Center(
                              child: Icon(
                                Icons.map_outlined,
                                color: colors.primary,
                                size: 42,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Positioned(
                      left: 10,
                      bottom: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surface.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x22000000),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Text(
                          '0.4 miles away',
                          style: TextStyle(
                            color: colors.onSurface,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Open until 9:00 PM today',
              style: TextStyle(
                color: colors.outline,
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
      secondChild: const SizedBox.shrink(),
    );
  }
}
