import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/navigation/route_guards.dart';
import 'core/storage/local_storage.dart';
import 'core/storage/token_storage.dart';
import 'features/auth/domain/models/auth_session.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoRouter.optionURLReflectsImperativeAPIs = true;

  final prefs = await SharedPreferences.getInstance();
  LocalStorage.init(prefs);
  await TokenStorage.init(prefs);

  // Restore persisted encrypted session or guest browsing mode
  final token = TokenStorage.instance.getAuthToken();
  final user = TokenStorage.instance.getAuthUser();
  if (token != null && token.isNotEmpty && user != null) {
    RouteGuards.updateSession(AuthSession(user: user, isGuest: false));
    if (!user.isPhoneVerified && LocalStorage.hasPendingSignupWelcome) {
      RouteGuards.allowAuthenticatedSignupCompletion = true;
    }
  } else if (TokenStorage.instance.isGuest) {
    RouteGuards.setGuest();
  }

  runApp(const ProviderScope(child: T9AApp()));
}
