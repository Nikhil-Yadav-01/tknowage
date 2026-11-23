import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/components/empty_view.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import '../data/dto/membership_dtos.dart';
import '../data/repositories/membership_repository_provider.dart';
import 'providers/profile_controller.dart';

/// Screen displaying tiered membership subscription plans and reading perks.
class MembershipPlansScreen extends ConsumerStatefulWidget {
  const MembershipPlansScreen({super.key});

  @override
  ConsumerState<MembershipPlansScreen> createState() =>
      _MembershipPlansScreenState();
}

class _MembershipPlansScreenState extends ConsumerState<MembershipPlansScreen> {
  bool _isProcessingPayment = false;

  Future<void> _handleSubscribe(MembershipPlanDto plan) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: Text('Subscribe to ${plan.planName}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'You will be billed ₹${plan.price.toStringAsFixed(0)} / ${plan.billingCycle.toLowerCase()}.',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              const Text(
                'Payment will be processed securely via Razorpay (Simulation Mode). Instant activation upon confirmation.',
                style: TextStyle(fontSize: 13),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogCtx).pop(true),
              child: const Text('Pay via Razorpay'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    setState(() => _isProcessingPayment = true);

    // Simulate payment transaction
    await Future.delayed(const Duration(milliseconds: 600));

    if (!mounted) return;

    setState(() => _isProcessingPayment = false);

    // Update profile controller state
    ref.read(profileControllerProvider.notifier).updateMembership(plan.planName);

    context.showSuccessSnackBar(
      'Payment verified! You are now subscribed to ${plan.planName}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final profile = ref.watch(profileControllerProvider).valueOrNull;
    final currentMembership = profile?.membershipStatus ?? 'Free Reader';
    final plansState = ref.watch(membershipPlansControllerProvider);

    return FullPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'Membership & Reading Perks',
      onBack: () => AppNavigator.pop(context),
      maxWidth: 750,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
      onRefresh: () =>
          ref.read(membershipPlansControllerProvider.notifier).refresh(),
      body: AsyncStateView<List<MembershipPlanDto>>(
        value: plansState,
        onRetry: () =>
            ref.read(membershipPlansControllerProvider.notifier).refresh(),
        emptyChecker: (plans) => plans.isEmpty,
        empty: const EmptyView(
          title: 'No Membership Plans Available',
          message:
              'There are currently no active membership tiers. Please check back later.',
        ),
        builder: (plans) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Current Active Plan Banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      colors.primaryContainer.withAlpha(120),
                      colors.primaryContainer.withAlpha(40),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.primary.withAlpha(60)),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: colors.primary,
                      radius: 22,
                      child: const Icon(
                        Icons.workspace_premium_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Current Membership',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: colors.outline,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            currentMembership,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: colors.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primary.withAlpha(30),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Active',
                        style: TextStyle(
                          color: colors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              Text(
                'Choose a Reading Plan',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Unlock unlimited reads, zero delivery fees, and substantial discounts.',
                style: TextStyle(fontSize: 13, color: colors.outline),
              ),
              const SizedBox(height: 20),

              // Render Plan Cards
              ...List.generate(plans.length, (index) {
                final plan = plans[index];
                final isPopular = plan.planId == 2;
                final isCurrent = currentMembership.toLowerCase().contains(
                      plan.planName.split(' ').first.toLowerCase(),
                    );

                return Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: _buildPlanCard(
                    plan,
                    isPopular: isPopular,
                    isCurrent: isCurrent,
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPlanCard(
    MembershipPlanDto plan, {
    required bool isPopular,
    required bool isCurrent,
  }) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isPopular ? colors.primary : colors.outlineVariant.withAlpha(120),
          width: isPopular ? 2 : 1,
        ),
        boxShadow: isPopular
            ? [
                BoxShadow(
                  color: colors.primary.withAlpha(25),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isPopular)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: colors.primary,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
              ),
              alignment: Alignment.center,
              child: const Text(
                'MOST POPULAR CHOICE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      plan.planName,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: colors.onSurface,
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '₹${plan.price.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: colors.primary,
                          ),
                        ),
                        Text(
                          ' /mo',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: colors.outline,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (plan.tagLine != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    plan.tagLine!,
                    style: TextStyle(fontSize: 13, color: colors.outline),
                  ),
                ],
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 12),
                ...plan.features.map((feat) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 18,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            feat.featureTitle,
                            style: TextStyle(
                              fontSize: 13.5,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: isCurrent || _isProcessingPayment
                        ? null
                        : () => _handleSubscribe(plan),
                    style: FilledButton.styleFrom(
                      backgroundColor:
                          isPopular ? colors.primary : colors.surfaceContainerHighest,
                      foregroundColor:
                          isPopular ? colors.onPrimary : colors.onSurface,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: isCurrent
                        ? const Text('Current Active Plan')
                        : const Text(
                            'Subscribe with Razorpay',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
