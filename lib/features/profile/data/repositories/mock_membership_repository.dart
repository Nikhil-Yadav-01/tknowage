import '../../../../core/errors/app_failure.dart';
import '../../data/dto/membership_dtos.dart';
import '../../domain/repositories/membership_repository.dart';

/// Concrete mock implementation of [MembershipRepository] for testing and offline mode.
class MockMembershipRepository implements MembershipRepository {
  final Duration simulatedDelay;
  final bool shouldThrow;
  final bool returnEmpty;
  final String activeTier;

  MockMembershipRepository({
    this.simulatedDelay = Duration.zero,
    this.shouldThrow = false,
    this.returnEmpty = false,
    this.activeTier = 'Free',
  });

  static const List<MembershipPlanDto> defaultPlans = [
    MembershipPlanDto(
      planId: 1,
      planName: 'Silver Reader',
      tagLine: 'Ideal for weekend and casual readers',
      price: 199.0,
      billingCycle: 'MONTHLY',
      durationInMonths: 1,
      features: [
        MembershipFeatureItemDto(
          featureId: 101,
          featureTitle: 'Free delivery on orders over ₹499',
        ),
        MembershipFeatureItemDto(
          featureId: 102,
          featureTitle: '10% discount on all peer book rentals',
        ),
        MembershipFeatureItemDto(
          featureId: 103,
          featureTitle: 'Hold up to 2 books concurrently',
        ),
        MembershipFeatureItemDto(
          featureId: 104,
          featureTitle: 'Standard customer support',
        ),
      ],
    ),
    MembershipPlanDto(
      planId: 2,
      planName: 'Gold Bibliophile',
      tagLine: 'Most popular among avid book lovers',
      price: 399.0,
      billingCycle: 'MONTHLY',
      durationInMonths: 1,
      features: [
        MembershipFeatureItemDto(
          featureId: 201,
          featureTitle: 'Zero delivery fees on all orders',
        ),
        MembershipFeatureItemDto(
          featureId: 202,
          featureTitle: '20% off peer rentals & book purchases',
        ),
        MembershipFeatureItemDto(
          featureId: 203,
          featureTitle: 'Hold up to 5 books concurrently',
        ),
        MembershipFeatureItemDto(
          featureId: 204,
          featureTitle: 'Early access to rare & new arrivals',
        ),
        MembershipFeatureItemDto(
          featureId: 205,
          featureTitle: 'Priority support line',
        ),
      ],
    ),
    MembershipPlanDto(
      planId: 3,
      planName: 'Platinum Scholar',
      tagLine: 'The ultimate reading experience for researchers',
      price: 699.0,
      billingCycle: 'MONTHLY',
      durationInMonths: 1,
      features: [
        MembershipFeatureItemDto(
          featureId: 301,
          featureTitle: 'Instant priority doorstep delivery',
        ),
        MembershipFeatureItemDto(
          featureId: 302,
          featureTitle: '30% discount across entire platform',
        ),
        MembershipFeatureItemDto(
          featureId: 303,
          featureTitle: 'Unlimited concurrent rental holds',
        ),
        MembershipFeatureItemDto(
          featureId: 304,
          featureTitle: 'Personal reading concierge & curator',
        ),
        MembershipFeatureItemDto(
          featureId: 305,
          featureTitle: 'Complimentary beverage at partner reading cafes',
        ),
      ],
    ),
  ];

  @override
  Future<List<MembershipPlanDto>> getMembershipPlans() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow) {
      throw const ServerFailure('Failed to load membership plans.', 500);
    }
    if (returnEmpty) {
      return const [];
    }
    return defaultPlans;
  }

  @override
  Future<String> getActiveMembershipTier() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    return activeTier;
  }

  @override
  Future<void> purchaseMembership(int planId) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow) {
      throw const ServerFailure('Failed to purchase membership plan.', 500);
    }
  }
}
