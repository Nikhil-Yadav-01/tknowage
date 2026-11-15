import 'package:flutter/material.dart';

import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import 'bank_details_screen.dart';
import 'widgets/bank_setup_widgets.dart';
import 'widgets/payout_add_method_card.dart';
import 'widgets/payout_method_tile.dart';
import 'widgets/payout_schedule_card.dart';

export 'widgets/payout_method_tile.dart' show PayoutMethodItem;

class PayoutMethodsScreen extends StatefulWidget {
  final PayoutMethodItem? initialBank;
  final String? initialUpi;
  final bool defaultToUpi;

  const PayoutMethodsScreen({
    super.key,
    this.initialBank,
    this.initialUpi,
    this.defaultToUpi = false,
  });

  @override
  State<PayoutMethodsScreen> createState() => _PayoutMethodsScreenState();
}

class _PayoutMethodsScreenState extends State<PayoutMethodsScreen> {
  late final List<PayoutMethodItem> methods;
  int primaryIndex = 0;

  @override
  void initState() {
    super.initState();

    methods = [
      if (widget.initialBank != null) widget.initialBank!,
      if (widget.initialUpi != null)
        PayoutMethodItem(
          title: widget.initialUpi!,
          subtitle: 'UPI ID • Verification pending',
          isBank: false,
        ),
    ];

    if (widget.defaultToUpi) {
      final index = methods.indexWhere((method) => !method.isBank);

      if (index >= 0) {
        primaryIndex = index;
      }
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _remove(int index) {
    if (index < 0 || index >= methods.length) return;

    setState(() {
      methods.removeAt(index);

      if (methods.isEmpty) {
        primaryIndex = 0;
      } else if (primaryIndex == index) {
        primaryIndex = 0;
      } else if (primaryIndex > index) {
        primaryIndex--;
      }
    });
  }

  void _menu(int index) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.star_outline),
                title: const Text('Set as Primary'),
                onTap: () {
                  setState(() {
                    primaryIndex = index;
                  });
                  Navigator.pop(sheetContext);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Remove Method'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _remove(index);
                },
              ),
              ListTile(
                leading: const Icon(Icons.close),
                title: const Text('Cancel'),
                onTap: () => Navigator.pop(sheetContext),
              ),
            ],
          ),
        );
      },
    );
  }

  void _addAccount() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BankDetailsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return FullPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'T9A',
      maxWidth: 700,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payout Methods',
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Manage where you receive your earnings '
            'from book sales and community tips.',
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          if (methods.isEmpty)
            BankSection(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'No payout methods yet. '
                  'Add a bank account to get started.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
              ),
            ),
          ...List.generate(methods.length, (index) {
            return PayoutMethodTile(
              item: methods[index],
              isPrimary: index == primaryIndex,
              onMenu: () => _menu(index),
            );
          }),
          const SizedBox(height: 12),
          PayoutAddMethodCard(onTap: _addAccount),
          const SizedBox(height: 19),
          const PayoutScheduleCard(),
          const SizedBox(height: 20),
          BankActionButton(
            text: 'Done',
            onPressed: () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              } else {
                _message('Payout methods ready for API integration');
              }
            },
          ),
        ],
      ),
    );
  }
}
