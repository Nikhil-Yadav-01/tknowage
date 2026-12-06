import '../../data/dto/membership_dtos.dart';

/// Abstract contract for Membership Plans & Benefits.
/// Matches backend: https://api.tknowage.in/api/Membership/*
abstract class MembershipRepository {
  /// Fetches available tiered membership plans.
  Future<List<MembershipPlanDto>> getMembershipPlans();

  /// Returns the current user's active membership tier (e.g. 'Gold', or 'Free' when none).
  Future<String> getActiveMembershipTier();

  /// Subscribes/purchases a membership plan by ID.
  Future<void> purchaseMembership(int planId);
}
