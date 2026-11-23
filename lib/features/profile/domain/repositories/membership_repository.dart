import '../../data/dto/membership_dtos.dart';

/// Abstract contract for Membership Plans & Benefits.
/// Matches backend: https://api.tknowage.in/api/Membership/*
abstract class MembershipRepository {
  /// Fetches available tiered membership plans.
  Future<List<MembershipPlanDto>> getMembershipPlans();

  /// Subscribes/purchases a membership plan by ID.
  Future<void> purchaseMembership(int planId);
}
