import 'verification_progress.dart';

/// Pure Dart domain model representing an authenticated user.
class AuthUser {
  final String id;
  final String name;
  final String email;
  final String phoneNumber;
  final String? token;
  final int? roleId;
  final String? roleName;
  final String? profileImageUrl;
  final bool isEmailVerified;
  final bool isPhoneVerified;
  final bool isKycVerified;
  final VerificationProgress? verificationProgress;

  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
    this.token,
    this.roleId,
    this.roleName,
    this.profileImageUrl,
    this.isEmailVerified = false,
    this.isPhoneVerified = false,
    this.isKycVerified = false,
    this.verificationProgress,
  });

  bool get isFullyAuthorized => isPhoneVerified && isKycVerified;

  AuthUser copyWith({
    String? id,
    String? name,
    String? email,
    String? phoneNumber,
    String? token,
    int? roleId,
    String? roleName,
    String? profileImageUrl,
    bool clearProfileImage = false,
    bool? isEmailVerified,
    bool? isPhoneVerified,
    bool? isKycVerified,
    VerificationProgress? verificationProgress,
  }) {
    return AuthUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      token: token ?? this.token,
      roleId: roleId ?? this.roleId,
      roleName: roleName ?? this.roleName,
      profileImageUrl:
          clearProfileImage ? null : (profileImageUrl ?? this.profileImageUrl),
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      isKycVerified: isKycVerified ?? this.isKycVerified,
      verificationProgress: verificationProgress ?? this.verificationProgress,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phoneNumber': phoneNumber,
        'token': token,
        'roleId': roleId,
        'roleName': roleName,
        'profileImageUrl': profileImageUrl,
        'isEmailVerified': isEmailVerified,
        'isPhoneVerified': isPhoneVerified,
        'isKycVerified': isKycVerified,
        if (verificationProgress != null)
          'verificationProgress': verificationProgress!.toJson(),
      };

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
        id: json['id']?.toString() ?? '',
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        phoneNumber: json['phoneNumber'] as String? ?? '',
        token: json['token'] as String?,
        roleId: (json['roleId'] as num?)?.toInt(),
        roleName: json['roleName'] as String?,
        profileImageUrl: json['profileImageUrl'] as String?,
        isEmailVerified: json['isEmailVerified'] as bool? ?? false,
        isPhoneVerified: json['isPhoneVerified'] as bool? ?? false,
        isKycVerified: json['isKycVerified'] as bool? ?? false,
        verificationProgress: json['verificationProgress'] is Map<String, dynamic>
            ? VerificationProgress.fromJson(
                json['verificationProgress'] as Map<String, dynamic>,
              )
            : null,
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
          roleId == other.roleId &&
          roleName == other.roleName &&
          profileImageUrl == other.profileImageUrl &&
          isEmailVerified == other.isEmailVerified &&
          isPhoneVerified == other.isPhoneVerified &&
          isKycVerified == other.isKycVerified &&
          verificationProgress == other.verificationProgress;

  @override
  int get hashCode => Object.hash(
        id,
        name,
        email,
        phoneNumber,
        token,
        roleId,
        roleName,
        profileImageUrl,
        isEmailVerified,
        isPhoneVerified,
        isKycVerified,
        verificationProgress,
      );
}
