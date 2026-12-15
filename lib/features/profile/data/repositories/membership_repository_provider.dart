import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../../wallet/data/repositories/razorpay_repository_provider.dart';
import '../../data/dto/membership_dtos.dart';
import '../../domain/repositories/membership_repository.dart';
import 'http_membership_repository.dart';

/// Riverpod provider exposing the live HTTP [MembershipRepository] backed by
/// `https://api.tknowage.in`.
final membershipRepositoryProvider = Provider<MembershipRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final session = ref.watch(authSessionProvider);
  final razorpayGateway = ref.watch(razorpayGatewayProvider);

  return HttpMembershipRepository(
    apiClient,
    isGuestSession: () => session.isGuestSession,
    razorpayGateway: razorpayGateway,
    customerDetails: () => (
      name: session.user?.name,
      email: session.user?.email,
      phone: session.user?.phoneNumber,
    ),
  );
});

/// Riverpod controller exposing the signed-in user's live membership tier
/// (`'Free'` when no active subscription exists).
final activeMembershipTierProvider = FutureProvider.autoDispose<String>((ref) {
  final repository = ref.watch(membershipRepositoryProvider);
  return repository.getActiveMembershipTier();
});

/// Riverpod controller managing membership plan state.
class MembershipPlansController
    extends AutoDisposeAsyncNotifier<List<MembershipPlanDto>> {
  @override
  FutureOr<List<MembershipPlanDto>> build() async {
    final repository = ref.watch(membershipRepositoryProvider);
    return repository.getMembershipPlans();
  }

  /// Pull-to-refresh handler that reloads membership plans and current tier.
  Future<void> refresh() async {
    ref.invalidate(activeMembershipTierProvider);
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
