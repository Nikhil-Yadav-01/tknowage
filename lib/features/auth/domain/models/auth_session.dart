import 'auth_user.dart';

/// Pure Dart domain model representing the current user session state.
class AuthSession {
  final AuthUser? user;
  final bool isGuest;

  const AuthSession({
    this.user,
    this.isGuest = false,
  });

  /// True if an authenticated user entity exists.
  bool get isAuthenticated => user != null;

  /// True if browsing in guest mode without authenticated credentials.
  bool get isGuestSession => isGuest && user == null;

  /// True if the user is neither authenticated nor explicitly in guest mode.
  bool get isUnauthenticated => user == null && !isGuest;

  /// Helper factory for an unauthenticated session.
  static const AuthSession unauthenticated = AuthSession();

  /// Helper factory for an explicit guest session.
  static const AuthSession guest = AuthSession(isGuest: true);

  AuthSession copyWith({
    AuthUser? user,
    bool? isGuest,
  }) {
    return AuthSession(
      user: user ?? this.user,
      isGuest: isGuest ?? this.isGuest,
    );
  }

  Map<String, dynamic> toJson() => {
        'user': user?.toJson(),
        'isGuest': isGuest,
      };

  factory AuthSession.fromJson(Map<String, dynamic> json) => AuthSession(
        user: json['user'] != null
            ? AuthUser.fromJson(json['user'] as Map<String, dynamic>)
            : null,
        isGuest: json['isGuest'] as bool? ?? false,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthSession &&
          runtimeType == other.runtimeType &&
          user == other.user &&
          isGuest == other.isGuest;

  @override
  int get hashCode => user.hashCode ^ isGuest.hashCode;
}
