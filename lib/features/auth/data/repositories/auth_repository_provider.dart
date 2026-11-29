import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../domain/repositories/auth_repository.dart';
import 'http_auth_repository.dart';
// import 'mock_auth_repository.dart';

/// Riverpod provider delivering the live [AuthRepository] implementation
/// connected to `https://api.tknowage.in`.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  // return MockAuthRepository();
  return HttpAuthRepository(ref.watch(apiClientProvider));
});
