import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/location/location_service.dart';
import '../../../../core/network/api_client.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../domain/repositories/home_repository.dart';
import 'http_home_repository.dart';

/// Riverpod provider exposing the live HTTP [HomeRepository] backed by
/// `https://api.tknowage.in`.
///
/// Rebuilds automatically when the active [authSessionProvider] changes
/// (login, logout, account switch, or Guest mode).
final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final session = ref.watch(authSessionProvider);
  final locationService = ref.watch(locationServiceProvider);

  return HttpHomeRepository(
    apiClient,
    currentUser: () => session.user,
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
