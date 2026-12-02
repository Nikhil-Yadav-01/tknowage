import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/location/location_service.dart';
import '../../../../core/network/api_client.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../domain/repositories/explore_repository.dart';
import 'http_explore_repository.dart';

/// Riverpod provider exposing the live HTTP [ExploreRepository] backed by
/// `https://api.tknowage.in`.
///
/// Rebuilds automatically when [authSessionProvider] changes (login/logout/guest).
/// In tests, this provider can be overridden via:
/// ```dart
/// exploreRepositoryProvider.overrideWithValue(myMockRepo)
/// ```
final exploreRepositoryProvider = Provider<ExploreRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final session = ref.watch(authSessionProvider);
  final locationService = ref.watch(locationServiceProvider);

  return HttpExploreRepository(
    apiClient,
    isGuestSession: () => session.isGuestSession,
    silentLocationReader: () async {
      try {
        final permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.always ||
            permission == LocationPermission.whileInUse) {
          return await locationService.fetchCurrentLocation();
        }
      } catch (_) {
        // Platform location channel unavailable (e.g., headless tests).
      }
      return null;
    },
  );
});
