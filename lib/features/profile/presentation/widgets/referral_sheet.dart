import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../core/utils/share_service.dart';
import '../../domain/models/referral_summary.dart';
import '../providers/profile_controller.dart';
import 'profile_sheet_container.dart';

/// Bottom sheet displaying `GET /api/Auth/MyReferrals` invite code and rewards.
class ReferralSheet extends ConsumerStatefulWidget {
  const ReferralSheet({super.key});

  @override
  ConsumerState<ReferralSheet> createState() => _ReferralSheetState();
}

class _ReferralSheetState extends ConsumerState<ReferralSheet> {
  late Future<ReferralSummary> _future;

  @override
  void initState() {
    super.initState();
    _future = ref.read(profileControllerProvider.notifier).loadMyReferrals();
  }

  void _reload() {
    setState(() {
      _future = ref.read(profileControllerProvider.notifier).loadMyReferrals();
    });
  }

  Future<void> _copyCode(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (mounted) context.showInfoSnackBar('Referral code copied: $code');
  }

  Future<void> _shareInvite(ReferralSummary summary) async {
    final code = summary.referralCode;
    final text = 'Join T9A (tknowage) with my referral code $code to rent & '
        'share books! Download at https://tknowage.in';
    final outcome = await ref.read(shareServiceProvider).shareText(
          text: text,
          subject: 'Join T9A with my referral code',
        );
    if (!mounted) return;
    if (outcome == ShareOutcome.copiedToClipboard) {
      context.showInfoSnackBar('Invite message copied to clipboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ProfileSheetContainer(
      child: FutureBuilder<ReferralSummary>(
        future: _future,
        builder: (context, snapshot) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('My Referrals & Rewards',
                      style: TextStyle(color: colors.onSurface, fontSize: 20, fontWeight: FontWeight.w700)),
                  IconButton(onPressed: () => AppNavigator.pop(context), icon: const Icon(Icons.close)),
                ],
              ),
              const SizedBox(height: 12),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (snapshot.hasError)
                _buildError(colors, AppFailure.from(snapshot.error!).message)
              else
                _buildSummary(colors, snapshot.data!),
            ],
          );
        },
      ),
    );
  }

  Widget _buildError(ColorScheme colors, String msg) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            Text(msg, style: TextStyle(color: colors.error)),
            const SizedBox(height: 10),
            OutlinedButton(onPressed: _reload, child: const Text('Try Again')),
          ],
        ),
      );

  Widget _buildSummary(ColorScheme colors, ReferralSummary summary) {
    final code = summary.referralCode.isEmpty ? 'N/A' : summary.referralCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colors.primaryContainer.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Your Invite Code', style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(code, style: TextStyle(color: colors.primary, fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Copy code',
                onPressed: summary.referralCode.isEmpty ? null : () => _copyCode(code),
                icon: const Icon(Icons.copy_rounded),
              ),
              FilledButton.icon(
                onPressed: summary.referralCode.isEmpty ? null : () => _shareInvite(summary),
                icon: const Icon(Icons.share_outlined, size: 17),
                label: const Text('Share'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            _statPill(colors, 'Joined', '${summary.totalJoined}'),
            const SizedBox(width: 8),
            _statPill(colors, 'Earned', '₹${summary.totalReward.toStringAsFixed(0)}'),
            const SizedBox(width: 8),
            _statPill(colors, 'Per Signup', '₹${summary.rewardPerSignup.toStringAsFixed(0)}'),
          ],
        ),
        const SizedBox(height: 14),
        if (summary.joined.isEmpty)
          Text('Share your code with friends to earn rewards when they sign up.',
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13))
        else
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 160),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: summary.joined.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final u = summary.joined[i];
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(u.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: u.joinedDate.isNotEmpty ? Text(u.joinedDate) : null,
                  trailing: Text('+₹${u.rewardAmount.toStringAsFixed(0)}',
                      style: TextStyle(color: colors.primary, fontWeight: FontWeight.w700)),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _statPill(ColorScheme colors, String label, String value) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(color: colors.surfaceContainerLow, borderRadius: BorderRadius.circular(12)),
          child: Column(
            children: [
              Text(value, style: TextStyle(color: colors.onSurface, fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(label, style: TextStyle(color: colors.onSurfaceVariant, fontSize: 11)),
            ],
          ),
        ),
      );
}
