import 'dart:math';

import '../../../../core/constants/mock_scenario.dart';
import '../../../../core/errors/app_failure.dart';
import '../../domain/models/kyc_status_data.dart';
import '../../domain/repositories/kyc_repository.dart';

export '../../../../core/constants/mock_scenario.dart';

/// Mock implementation of [KycRepository] for testing and offline development.
class MockKycRepository implements KycRepository {
  final Duration simulatedDelay;
  final MockScenario scenario;
  final bool shouldThrow;
  final bool returnEmpty;
  final KycReviewStatus initialStatus;

  MockKycRepository({
    this.simulatedDelay = Duration.zero,
    this.scenario = MockScenario.normal,
    this.shouldThrow = false,
    this.returnEmpty = false,
    this.initialStatus = KycReviewStatus.notStarted,
  });

  late KycStatusData _currentStatusData = KycStatusData(status: initialStatus);

  @override
  Future<KycStatusData> getKycStatus() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Unable to load identity verification status. Please try again.',
      );
    }
    if (returnEmpty || scenario == MockScenario.forceEmpty) {
      return const KycStatusData(
        heroTitle: '',
        heroSubtitle: '',
        requirements: [],
        benefits: [],
      );
    }
    if (scenario == MockScenario.randomSimulation) {
      final double randomVal = Random().nextDouble();
      if (randomVal < 0.25) {
        throw const NetworkFailure(
          'Simulated connection error while fetching KYC status.',
        );
      }
      if (randomVal < 0.40) {
        return const KycStatusData(
          heroTitle: '',
          heroSubtitle: '',
          requirements: [],
          benefits: [],
        );
      }
    }
    return _currentStatusData;
  }

  @override
  Future<KycStatusData> updateKycStatus(KycReviewStatus status) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Unable to update identity verification status.',
      );
    }
    _currentStatusData = _currentStatusData.copyWith(status: status);
    return _currentStatusData;
  }
}
