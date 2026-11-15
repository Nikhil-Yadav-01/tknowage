import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import 'bank_setup_widgets.dart';

class PayoutMethodItem {
  final String title;
  final String subtitle;
  final bool isBank;

  const PayoutMethodItem({
    required this.title,
    required this.subtitle,
    required this.isBank,
  });
}

class PayoutMethodTile extends StatelessWidget {
  final PayoutMethodItem item;
  final bool isPrimary;
  final VoidCallback onMenu;

  const PayoutMethodTile({
    super.key,
    required this.item,
    required this.isPrimary,
    required this.onMenu,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: BankSection(
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: colors.secondaryContainer,
              child: Icon(
                item.isBank ? Icons.account_balance : Icons.qr_code_2,
                color: colors.primary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: colors.onSurface,
                    ),
                  ),
                  if (isPrimary) ...[
                    const SizedBox(height: 5),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colors.secondaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'PRIMARY',
                          style: TextStyle(
                            color: colors.primary,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 5),
                  Text(
                    item.subtitle,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(icon: const Icon(Icons.more_vert), onPressed: onMenu),
          ],
        ),
      ),
    );
  }
}
