/// Pure Dart domain model representing an authenticated user.
class AuthUser {
  final String id;
  final String name;
  final String email;
  final String phoneNumber;
  final String? token;
  final int? roleId;
  final bool isEmailVerified;
  final bool isPhoneVerified;

  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
    this.token,
    this.roleId,
    this.isEmailVerified = false,
    this.isPhoneVerified = false,
  });

  AuthUser copyWith({
    String? id,
    String? name,
    String? email,
    String? phoneNumber,
    String? token,
    int? roleId,
    bool? isEmailVerified,
    bool? isPhoneVerified,
  }) {
    return AuthUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      token: token ?? this.token,
      roleId: roleId ?? this.roleId,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phoneNumber': phoneNumber,
        'token': token,
        'roleId': roleId,
        'isEmailVerified': isEmailVerified,
        'isPhoneVerified': isPhoneVerified,
      };

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        phoneNumber: json['phoneNumber'] as String,
        token: json['token'] as String?,
        roleId: json['roleId'] as int?,
        isEmailVerified: json['isEmailVerified'] as bool? ?? false,
        isPhoneVerified: json['isPhoneVerified'] as bool? ?? false,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthUser &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          email == other.email &&
          phoneNumber == other.phoneNumber &&
          token == other.token &&
          isEmailVerified == other.isEmailVerified &&
          isPhoneVerified == other.isPhoneVerified;

  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      email.hashCode ^
      phoneNumber.hashCode ^
      token.hashCode ^
      isEmailVerified.hashCode ^
      isPhoneVerified.hashCode;
}
