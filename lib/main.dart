import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/navigation/route_guards.dart';
import 'core/storage/auth_flow_stage.dart';
import 'core/storage/local_storage.dart';
import 'core/storage/token_storage.dart';
import 'features/auth/domain/models/auth_session.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoRouter.optionURLReflectsImperativeAPIs = true;

  final prefs = await SharedPreferences.getInstance();
  LocalStorage.init(prefs);
  await TokenStorage.init(prefs);

  // Restore persisted encrypted single-user session & stage or guest browsing mode
  final token = TokenStorage.instance.getAuthToken();
  final savedUser = TokenStorage.instance.getAuthUser();
  if (token != null && token.isNotEmpty && savedUser != null) {
    final stage = TokenStorage.instance.resolveResumableStage(savedUser);
    final hydratedUser = savedUser.copyWith(
      isPhoneVerified: savedUser.isPhoneVerified || stage.isPhoneOtpVerified,
      isKycVerified: savedUser.isKycVerified || stage.isBankDetailsSubmitted,
    );
    RouteGuards.updateSession(
      AuthSession(user: hydratedUser, isGuest: false),
      stage: stage,
    );
    if (stage == AuthFlowStage.authenticatedPendingWelcome) {
      RouteGuards.allowAuthenticatedSignupCompletion = true;
    }
  } else if (TokenStorage.instance.isGuest) {
    RouteGuards.setGuest();
  }

  runApp(const ProviderScope(child: T9AApp()));
}
