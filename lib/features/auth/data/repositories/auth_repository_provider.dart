import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/auth_repository.dart';
import 'mock_auth_repository.dart';

/// Riverpod provider delivering the [AuthRepository] implementation.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return MockAuthRepository();
});
