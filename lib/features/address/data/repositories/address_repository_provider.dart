import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/location/location_service.dart';
import '../../../../core/network/api_client.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../domain/repositories/address_repository.dart';
import 'http_address_repository.dart';

/// Riverpod provider exposing the live HTTP [AddressRepository] backed by
/// `https://api.tknowage.in`.
final addressRepositoryProvider = Provider<AddressRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final locationService = ref.watch(locationServiceProvider);
  final isGuest = ref.watch(
    authSessionProvider.select((session) => session.isGuestSession),
  );

  return HttpAddressRepository(
    apiClient,
    locationService: locationService,
    isGuestSession: () => isGuest,
  );
});
