import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import 'providers/payout_methods_controller.dart';
import 'widgets/bank_setup_widgets.dart';
import 'widgets/payout_add_method_card.dart';
import 'widgets/payout_method_tile.dart';
import 'widgets/payout_methods_loading_skeleton.dart';
import 'widgets/payout_schedule_card.dart';

export 'widgets/payout_method_tile.dart' show PayoutMethodItem;

/// Presentation screen for configuring and viewing payout disbursement accounts.
class PayoutMethodsScreen extends ConsumerWidget {
  final PayoutMethodItem? initialBank;
  final String? initialUpi;
  final bool defaultToUpi;

  const PayoutMethodsScreen({
    super.key,
    this.initialBank,
    this.initialUpi,
    this.defaultToUpi = false,
  });

  PayoutMethodsQuery get query => PayoutMethodsQuery(
        initialBank: initialBank,
        initialUpi: initialUpi,
        defaultToUpi: defaultToUpi,
      );

  void _showMethodMenu({
    required BuildContext context,
    required WidgetRef ref,
    required PayoutMethodItem item,
  }) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Wrap(
            children: [
              if (!item.isPrimary)
                ListTile(
                  leading: const Icon(Icons.star_outline),
                  title: const Text('Set as Primary'),
                  onTap: () async {
                    AppNavigator.pop(sheetContext);
                    await ref
                        .read(payoutMethodsControllerProvider(query).notifier)
                        .setPrimary(item.id);
                    if (context.mounted) {
                      context.showSuccessSnackBar(
                        '${item.title} set as primary payout method',
                      );
                    }
                  },
                ),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Remove Method'),
                onTap: () async {
                  AppNavigator.pop(sheetContext);
                  await ref
                      .read(payoutMethodsControllerProvider(query).notifier)
                      .removeMethod(item.id);
                  if (context.mounted) {
                    context.showSuccessSnackBar(
                      '${item.title} removed from payout methods',
                    );
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.close),
                title: const Text('Cancel'),
                onTap: () => AppNavigator.pop(sheetContext),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final asyncData = ref.watch(payoutMethodsControllerProvider(query));

    return FullPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'T9A',
      maxWidth: 700,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
      body: AsyncStateView<PayoutMethodsData>(
        value: asyncData,
        loading: const PayoutMethodsLoadingSkeleton(),
        onRetry: () =>
            ref.read(payoutMethodsControllerProvider(query).notifier).refresh(),
        builder: (data) {
          final methods = data.methods;

          return RefreshIndicator(
            onRefresh: () => ref
                .read(payoutMethodsControllerProvider(query).notifier)
                .refresh(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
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
                    final item = methods[index];
                    return PayoutMethodTile(
                      item: item,
                      isPrimary: item.isPrimary,
                      onMenu: () => _showMethodMenu(
                        context: context,
                        ref: ref,
                        item: item,
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                  PayoutAddMethodCard(
                    onTap: () => AppNavigator.toBankDetails(context),
                  ),
                  const SizedBox(height: 19),
                  const PayoutScheduleCard(),
                  const SizedBox(height: 20),
                  BankActionButton(
                    text: 'Done',
                    onPressed: () {
                      if (AppNavigator.canPop(context)) {
                        AppNavigator.pop(context);
                      } else {
                        context.showInfoSnackBar(
                          'Payout methods ready for API integration',
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
