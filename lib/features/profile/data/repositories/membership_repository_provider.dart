import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/dto/membership_dtos.dart';
import '../../domain/repositories/membership_repository.dart';
import 'mock_membership_repository.dart';

/// Riverpod provider for [MembershipRepository].
final membershipRepositoryProvider = Provider<MembershipRepository>((ref) {
  return MockMembershipRepository();
});

/// Riverpod controller managing membership plan state.
class MembershipPlansController
    extends AutoDisposeAsyncNotifier<List<MembershipPlanDto>> {
  @override
  FutureOr<List<MembershipPlanDto>> build() async {
    final repository = ref.watch(membershipRepositoryProvider);
    return repository.getMembershipPlans();
  }

  /// Pull-to-refresh handler that reloads membership plans.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(membershipRepositoryProvider);
      return repository.getMembershipPlans();
    });
  }
}

/// Provider for [MembershipPlansController].
final membershipPlansControllerProvider = AutoDisposeAsyncNotifierProvider<
    MembershipPlansController, List<MembershipPlanDto>>(
  MembershipPlansController.new,
);
