import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/components/empty_view.dart';
import '../../auth/presentation/providers/auth_session_provider.dart';
import '../../orders/presentation/providers/orders_controller.dart';
import '../data/dto/membership_dtos.dart';
import '../data/repositories/membership_repository_provider.dart';
import 'providers/profile_controller.dart';
import 'widgets/luxury_subscription_dialog.dart';
import 'widgets/membership_scenery_decorations.dart';
import 'widgets/metallic_thread_border.dart';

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
    if (_isProcessingPayment) return;
    final confirmed = await showLuxurySubscriptionDialog(
      context,
      plan: plan,
    );

    if (confirmed != true || !mounted) return;

    final session = ref.read(authSessionProvider);
    if (session.isGuestSession) {
      context.showInfoSnackBar('Please sign in to subscribe to a membership plan.');
      AppNavigator.toLogin(context);
      return;
    }

    setState(() => _isProcessingPayment = true);
    try {
      await ref
          .read(membershipRepositoryProvider)
          .purchaseMembership(plan.planId);
      if (!mounted) return;

      ref.invalidate(activeMembershipTierProvider);
      ref.invalidate(membershipPlansControllerProvider);
      ref.invalidate(ordersControllerProvider);
      ref.invalidate(profileControllerProvider);

      context.showSuccessSnackBar(
        'Payment verified for ${plan.planName}. Syncing your membership status from the server.',
      );
    } catch (e) {
      if (!mounted) return;
      context.showErrorSnackBar(AppFailure.from(e).message);
    } finally {
      if (mounted) {
        setState(() => _isProcessingPayment = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final activeTier = ref.watch(activeMembershipTierProvider).valueOrNull;
    final profileTier =
        ref.watch(profileControllerProvider).valueOrNull?.membershipStatus;
    final currentMembership = (activeTier != null && activeTier.isNotEmpty)
        ? activeTier
        : ((profileTier != null && profileTier.isNotEmpty)
            ? profileTier
            : 'Free');
    final plansState = ref.watch(membershipPlansControllerProvider);

    return PopScope(
      canPop: !_isProcessingPayment,
      child: Scaffold(
      backgroundColor: const Color(0xFFF7F3EB),
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            // Ambient Library Top Header Glow
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 240,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF221610), // Rich dark mahogany
                      Color(0xFF382419), // Warm antique wood
                      Color(0x99573B28), // Fading warm amber
                      Colors.transparent,
                    ],
                    stops: [0.0, 0.45, 0.75, 1.0],
                  ),
                ),
              ),
            ),
            // Warm Reading Lamp Radial Glow on upper-right
            Positioned(
              top: -40,
              right: -30,
              width: 260,
              height: 260,
              child: Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Color(0x4DFFA726),
                      Color(0x1AFFB74D),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            // Foliage Emerald Ambient Tint on upper-left
            Positioned(
              top: -30,
              left: -30,
              width: 200,
              height: 200,
              child: Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Color(0x332E7D32),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            // Botanical green ivy leaves peeking from the left
            const Positioned(
              top: 230,
              left: -8,
              child: BotanicalLeavesBranch(),
            ),
            // Vintage brass reading lamp with books on the right
            const Positioned(
              top: 175,
              right: 0,
              child: VintageDeskLampWithBooks(),
            ),
            // Main Content Area with Custom App Bar & Body
            Column(
              children: [
                _buildLuxuryAppBar(context),
                Expanded(
                  child: AsyncStateView<List<MembershipPlanDto>>(
                    value: plansState,
                    onRetry: () => ref
                        .read(membershipPlansControllerProvider.notifier)
                        .refresh(),
                    emptyChecker: (plans) => plans.isEmpty,
                    empty: const EmptyView(
                      title: 'No Membership Plans Available',
                      message:
                          'There are currently no active membership tiers. Please check back later.',
                    ),
                    builder: (plans) {
                      return RefreshIndicator(
                        onRefresh: () => ref
                            .read(membershipPlansControllerProvider.notifier)
                            .refresh(),
                        color: colors.primary,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 680),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Current Membership Metallic Plaque
                                  _CurrentMembershipPlaque(
                                    membershipStatus: currentMembership,
                                  ),
                                  const SizedBox(height: 26),

                                  // Choose a Reading Plan Section Header
                                  const _SectionOrnamentHeader(),
                                  const SizedBox(height: 22),

                                  // Tier Cards
                                  ...List.generate(plans.length, (index) {
                                    final plan = plans[index];
                                    final isPopular = plan.planId == 2 ||
                                        plan.planName.toLowerCase().contains('gold');
                                    final currentNormalized =
                                        currentMembership.trim().toLowerCase();
                                    final isCurrent =
                                        currentNormalized.isNotEmpty &&
                                            currentNormalized != 'free' &&
                                            currentNormalized != 'free reader' &&
                                            currentNormalized != 'free plan' &&
                                            currentNormalized.contains(
                                              plan.planName
                                                  .split(' ')
                                                  .first
                                                  .trim()
                                                  .toLowerCase(),
                                            );

                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 22),
                                      child: _LuxuryPlanCard(
                                        plan: plan,
                                        isPopular: isPopular,
                                        isCurrent: isCurrent,
                                        isProcessingPayment: _isProcessingPayment,
                                        onSubscribe: () => _handleSubscribe(plan),
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            if (_isProcessingPayment)
              const Positioned.fill(
                child: _PaymentProcessingOverlay(),
              ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildLuxuryAppBar(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    return Container(
      padding: EdgeInsets.only(
        top: topPadding > 0 ? topPadding + 4 : 16,
        left: 12,
        right: 16,
        bottom: 12,
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: Colors.white,
              size: 24,
            ),
            onPressed: () => AppNavigator.pop(context),
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const GoldenFeatherQuillIcon(),
                const SizedBox(height: 3),
                const Text(
                  'Membership',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFFFF9F2),
                    fontFamily: 'serif',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.2),
              ),
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              color: Color(0xFFFDE68A),
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}

enum MembershipPlanTier { silver, gold, platinum }

/// Luxury Beveled Plaque displaying user's current tier
class _CurrentMembershipPlaque extends StatelessWidget {
  final String membershipStatus;

  const _CurrentMembershipPlaque({
    required this.membershipStatus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFF1F5F9),
            Color(0xFFE2E8F0),
            Color(0xFFFFFFFF),
            Color(0xFFCBD5E1),
          ],
          stops: [0.0, 0.25, 0.5, 0.75, 1.0],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
          BoxShadow(
            color: Color(0x66FFFFFF),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          const _LaurelCrestBadge(tier: MembershipPlanTier.platinum),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Current Membership',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  membershipStatus,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'serif',
                    color: Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF221D1A),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.4),
                width: 1,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x26000000),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.workspace_premium_rounded,
                  color: Color(0xFFF59E0B),
                  size: 14,
                ),
                SizedBox(width: 4),
                Text(
                  'Active',
                  style: TextStyle(
                    color: Color(0xFFFEF3C7),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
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

/// Classical arrow & book ornament section header
class _SectionOrnamentHeader extends StatelessWidget {
  const _SectionOrnamentHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 36,
              height: 1,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, Color(0xFF8C6239)],
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 9,
              color: Color(0xFF8C6239),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFEADCC9).withValues(alpha: 0.6),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_stories_rounded,
                size: 16,
                color: Color(0xFF7A4E24),
              ),
            ),
            const SizedBox(width: 8),
            Transform.rotate(
              angle: 3.14159,
              child: const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 9,
                color: Color(0xFF8C6239),
              ),
            ),
            const SizedBox(width: 4),
            Container(
              width: 36,
              height: 1,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF8C6239), Colors.transparent],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        const Text(
          'Choose a Reading Plan',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 27,
            fontFamily: 'serif',
            fontWeight: FontWeight.w800,
            color: Color(0xFF1B1510),
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Unlock unlimited reads, zero delivery fees, and substantial discounts.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: Color(0xFF5E544A),
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

/// The Luxury Tier Card (Silver, Gold, Platinum)
class _LuxuryPlanCard extends StatelessWidget {
  final MembershipPlanDto plan;
  final bool isPopular;
  final bool isCurrent;
  final bool isProcessingPayment;
  final VoidCallback onSubscribe;

  const _LuxuryPlanCard({
    required this.plan,
    required this.isPopular,
    required this.isCurrent,
    required this.isProcessingPayment,
    required this.onSubscribe,
  });

  MembershipPlanTier get _tier {
    final name = plan.planName.toLowerCase();
    if (name.contains('silver')) return MembershipPlanTier.silver;
    if (name.contains('gold') || isPopular) return MembershipPlanTier.gold;
    return MembershipPlanTier.platinum;
  }

  @override
  Widget build(BuildContext context) {
    switch (_tier) {
      case MembershipPlanTier.silver:
        return _buildSilverCard(context);
      case MembershipPlanTier.gold:
        return _buildGoldCard(context);
      case MembershipPlanTier.platinum:
        return _buildPlatinumCard(context);
    }
  }

  Widget _buildSilverCard(BuildContext context) {
    return MetallicThreadBorderContainer(
      tier: MembershipPlanTier.silver,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildCardHeader(
              tier: MembershipPlanTier.silver,
              titleColor: const Color(0xFF0F172A),
              subtitleColor: const Color(0xFF475569),
              pillBorderColor: const Color(0xFFCBD5E1),
              pillBgColor: const Color(0xCCFFFFFF),
              priceColor: const Color(0xFF0F172A),
            ),
            const SizedBox(height: 12),
            Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    const Color(0xFF94A3B8).withValues(alpha: 0.35),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 90,
                  child: _VectorSilverBooksArt(),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _buildFeaturesList(
                    checkColor: const Color(0xFF5A6678),
                    textColor: const Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildCTAButton(
              isSilver: true,
              bgColor: const Color(0xFFCBD5E1),
              fgColor: const Color(0xFF0F172A),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoldCard(BuildContext context) {
    return MetallicThreadBorderContainer(
      tier: MembershipPlanTier.gold,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 26, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildCardHeader(
                  tier: MembershipPlanTier.gold,
                  titleColor: const Color(0xFF261202),
                  subtitleColor: const Color(0xFF5C2D04),
                  pillBorderColor: const Color(0xFFF59E0B),
                  pillBgColor: const Color(0xE6FDE68A),
                  priceColor: const Color(0xFF261202),
                ),
                const SizedBox(height: 12),
                Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        const Color(0xFFB45309).withValues(alpha: 0.35),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 90,
                      child: _VectorGoldQuillArt(),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildFeaturesList(
                        checkColor: const Color(0xFF8C5214),
                        textColor: const Color(0xFF2A1503),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildCTAButton(
                  isSilver: false,
                  bgColor: const Color(0xFF240E02),
                  fgColor: const Color(0xFFFDE68A),
                  borderColor: const Color(0xFFF59E0B),
                ),
              ],
            ),
          ),
          // Most Popular Ribbon at top-left
          Positioned(
            top: 0,
            left: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF78350F), Color(0xFFB45309)],
                ),
                borderRadius: BorderRadius.only(
                  bottomRight: Radius.circular(12),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.star_rounded,
                    color: Color(0xFFFDE68A),
                    size: 13,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'MOST POPULAR CHOICE',
                    style: TextStyle(
                      color: Color(0xFFFEF3C7),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.9,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlatinumCard(BuildContext context) {
    return MetallicThreadBorderContainer(
      tier: MembershipPlanTier.platinum,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildCardHeader(
              tier: MembershipPlanTier.platinum,
              titleColor: const Color(0xFF0F172A),
              subtitleColor: const Color(0xFF334155),
              pillBorderColor: const Color(0xFF94A3B8),
              pillBgColor: const Color(0xCCFFFFFF),
              priceColor: const Color(0xFF0F172A),
            ),
            const SizedBox(height: 12),
            Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    const Color(0xFF64748B).withValues(alpha: 0.35),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 90,
                  child: _VectorPlatinumCrownArt(),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _buildFeaturesList(
                    checkColor: const Color(0xFF475569),
                    textColor: const Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildCTAButton(
              isSilver: false,
              bgColor: isCurrent
                  ? const Color(0xFFCBD5E1)
                  : const Color(0xFF0F172A),
              fgColor: isCurrent
                  ? const Color(0xFF334155)
                  : const Color(0xFFFFFFFF),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardHeader({
    required MembershipPlanTier tier,
    required Color titleColor,
    required Color subtitleColor,
    required Color pillBorderColor,
    required Color pillBgColor,
    required Color priceColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _LaurelCrestBadge(tier: tier),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                plan.planName,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'serif',
                  color: titleColor,
                ),
              ),
              if (plan.tagLine != null) ...[
                const SizedBox(height: 2),
                Text(
                  plan.tagLine!,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: subtitleColor,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        Padding(
          padding: const EdgeInsets.only(top: 4, right: 4),
          child: Icon(
            Icons.menu_book_rounded,
            size: 15,
            color: pillBorderColor.withValues(alpha: 0.75),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: pillBgColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: pillBorderColor, width: 1.2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '₹${plan.price.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'serif',
                  color: priceColor,
                ),
              ),
              Text(
                ' /mo',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: subtitleColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturesList({
    required Color checkColor,
    required Color textColor,
  }) {
    final items = plan.features.isNotEmpty
        ? plan.features
        : const [
            MembershipFeatureItemDto(
              featureTitle: 'Core reader membership benefits included',
            ),
          ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((feat) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 3.5),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 8.5,
                backgroundColor: checkColor,
                child: const Icon(
                  Icons.check_rounded,
                  size: 11,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  feat.featureTitle,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCTAButton({
    required bool isSilver,
    required Color bgColor,
    required Color fgColor,
    Color? borderColor,
  }) {
    if (isCurrent) {
      return Container(
        height: 48,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: const Color(0xFF94A3B8),
            width: 1.2,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_rounded, size: 18, color: fgColor),
            const SizedBox(width: 8),
            Text(
              'Current Active Plan',
              style: TextStyle(
                color: fgColor,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: bgColor,
        gradient: isSilver
            ? const LinearGradient(
                colors: [Color(0xFFF8FAFC), Color(0xFFCBD5E1)],
              )
            : null,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: borderColor ?? const Color(0xFFCBD5E1),
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: isProcessingPayment ? null : onSubscribe,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Subscribe',
                style: TextStyle(
                  color: fgColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward_rounded, size: 16, color: fgColor),
            ],
          ),
        ),
      ),
    );
  }
}

/// Circular Laurel Crest Badge (Silver, Gold, Platinum)
class _LaurelCrestBadge extends StatelessWidget {
  final MembershipPlanTier tier;

  const _LaurelCrestBadge({required this.tier});

  @override
  Widget build(BuildContext context) {
    Color ringColor;
    Color iconColor;
    Color bgColor;

    switch (tier) {
      case MembershipPlanTier.silver:
        ringColor = const Color(0xFF64748B);
        iconColor = const Color(0xFF334155);
        bgColor = const Color(0xFFE2E8F0);
        break;
      case MembershipPlanTier.gold:
        ringColor = const Color(0xFFB45309);
        iconColor = const Color(0xFF78350F);
        bgColor = const Color(0xFFFEF3C7);
        break;
      case MembershipPlanTier.platinum:
        ringColor = const Color(0xFF475569);
        iconColor = const Color(0xFF1E293B);
        bgColor = const Color(0xFFE0F2FE);
        break;
    }

    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
        border: Border.all(color: ringColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: ringColor.withValues(alpha: 0.2),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Laurel wreath ring
          Icon(
            Icons.military_tech_rounded,
            size: 40,
            color: ringColor.withValues(alpha: 0.35),
          ),
          // Center open book
          Icon(
            Icons.auto_stories_rounded,
            size: 20,
            color: iconColor,
          ),
          // Top mini crown
          Positioned(
            top: 5,
            child: Icon(
              Icons.workspace_premium_rounded,
              size: 11,
              color: ringColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Stylized 3D Vector Representation of Silver Books
class _VectorSilverBooksArt extends StatelessWidget {
  const _VectorSilverBooksArt();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 85,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // Liquid chrome wave base
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 22,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFCBD5E1), Color(0xFFF8FAFC), Color(0xFF94A3B8)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          // Bottom book
          Positioned(
            bottom: 8,
            child: Container(
              width: 72,
              height: 28,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFF94A3B8), width: 1.2),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x26000000),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                size: 16,
                color: Color(0xFF64748B),
              ),
            ),
          ),
          // Top book tilted
          Positioned(
            bottom: 24,
            child: Transform.rotate(
              angle: -0.06,
              child: Container(
                width: 66,
                height: 26,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFFFF),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x26000000),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.auto_stories_rounded,
                  size: 16,
                  color: Color(0xFF475569),
                ),
              ),
            ),
          ),
          // Satin Ribbon Bookmark hanging down
          Positioned(
            bottom: 4,
            left: 20,
            child: Container(
              width: 8,
              height: 38,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFFFFF), Color(0xFF94A3B8)],
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Stylized 3D Vector Representation of Golden Open Book & Feather Quill
class _VectorGoldQuillArt extends StatelessWidget {
  const _VectorGoldQuillArt();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 85,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Glowing open book
          Positioned(
            bottom: 4,
            child: Container(
              width: 78,
              height: 48,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFEF3C7), Color(0xFFFDE68A)],
                ),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFB45309), width: 1.4),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x40D97706),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                size: 28,
                color: Color(0xFF78350F),
              ),
            ),
          ),
          // Golden inkwell
          Positioned(
            bottom: 2,
            right: 4,
            child: Container(
              width: 18,
              height: 20,
              decoration: BoxDecoration(
                color: const Color(0xFF78350F),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFFFBBF24), width: 1),
              ),
            ),
          ),
          // Slanted Golden Feather Quill Pen
          Positioned(
            top: 2,
            right: 12,
            child: Transform.rotate(
              angle: 0.35,
              child: const Icon(
                Icons.history_edu_rounded,
                size: 42,
                color: Color(0xFF5C2D04),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Stylized 3D Vector Representation of Platinum Diamond Crown
class _VectorPlatinumCrownArt extends StatelessWidget {
  const _VectorPlatinumCrownArt();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 85,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Base platinum books stack
          Positioned(
            bottom: 2,
            child: Container(
              width: 76,
              height: 30,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFF94A3B8), width: 1.2),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                size: 18,
                color: Color(0xFF475569),
              ),
            ),
          ),
          // Majestic Faceted Diamond Crown
          Positioned(
            top: 6,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Color(0x80FFFFFF),
                    Colors.transparent,
                  ],
                ),
              ),
              child: const Icon(
                Icons.diamond_rounded,
                size: 38,
                color: Color(0xFF0F172A),
              ),
            ),
          ),
          // Rainbow holographic sparkle star
          const Positioned(
            top: 4,
            right: 8,
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 16,
              color: Color(0xFF38BDF8),
            ),
          ),
        ],
      ),
    );
  }
}

/// Non-dismissible full-screen overlay shown while creating or verifying a
/// membership payment so the user gets immediate feedback and cannot double-tap.
class _PaymentProcessingOverlay extends StatelessWidget {
  const _PaymentProcessingOverlay();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const ModalBarrier(
          dismissible: false,
          color: Color(0x73000000),
        ),
        Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 32),
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            decoration: BoxDecoration(
              color: const Color(0xFF221610),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.45),
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x4D000000),
                  blurRadius: 24,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 34,
                  height: 34,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(Color(0xFFFDE68A)),
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  'Processing payment...',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFFFF9F2),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Please wait and do not close this screen.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFE2D3C1),
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
