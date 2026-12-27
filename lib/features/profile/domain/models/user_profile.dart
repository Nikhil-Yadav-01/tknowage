/// Pure Dart domain model representing user profile, membership, and preferences.
///
/// Has ZERO Flutter or Riverpod dependencies.
class UserProfile {
  final String id;
  final String name;
  final String email;
  final String profileImageUrl;
  final String membershipStatus;
  final String kycStatus;
  final int booksRented;
  final int booksListed;
  final double totalSaved;
  final bool notificationsEnabled;
  final bool darkModeEnabled;
  final String mobile;
  final String roleName;
  final int? roleId;
  final String referralCode;

  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.profileImageUrl,
    required this.membershipStatus,
    required this.kycStatus,
    required this.booksRented,
    required this.booksListed,
    required this.totalSaved,
    this.notificationsEnabled = true,
    this.darkModeEnabled = false,
    this.mobile = '',
    this.roleName = '',
    this.roleId,
    this.referralCode = '',
  });

  bool get isEmpty => id.isEmpty && name.isEmpty;

  /// Platform administrator accounts (Admin=3) can access `/api/Gst/*` billing.
  bool get isAdminRole {
    if (roleId == 3) return true;
    return roleName.trim().toLowerCase() == 'admin';
  }

  /// Business/seller accounts (Lister=2, Vendor=4, Cafes=5).
  bool get isBusinessRole {
    if (roleId == 2 || roleId == 4 || roleId == 5) return true;
    final clean = roleName.trim().toLowerCase();
    return clean == 'lister' ||
        clean == 'vendor' ||
        clean == 'cafes' ||
        clean == 'cafe';
  }

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? profileImageUrl,
    String? membershipStatus,
    String? kycStatus,
    int? booksRented,
    int? booksListed,
    double? totalSaved,
    bool? notificationsEnabled,
    bool? darkModeEnabled,
    String? mobile,
    String? roleName,
    int? roleId,
    String? referralCode,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      membershipStatus: membershipStatus ?? this.membershipStatus,
      kycStatus: kycStatus ?? this.kycStatus,
      booksRented: booksRented ?? this.booksRented,
      booksListed: booksListed ?? this.booksListed,
      totalSaved: totalSaved ?? this.totalSaved,
      notificationsEnabled:
          notificationsEnabled ?? this.notificationsEnabled,
      darkModeEnabled: darkModeEnabled ?? this.darkModeEnabled,
      mobile: mobile ?? this.mobile,
      roleName: roleName ?? this.roleName,
      roleId: roleId ?? this.roleId,
      referralCode: referralCode ?? this.referralCode,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'profileImageUrl': profileImageUrl,
    'membershipStatus': membershipStatus,
    'kycStatus': kycStatus,
    'booksRented': booksRented,
    'booksListed': booksListed,
    'totalSaved': totalSaved,
    'notificationsEnabled': notificationsEnabled,
    'darkModeEnabled': darkModeEnabled,
    'mobile': mobile,
    'roleName': roleName,
    'roleId': roleId,
    'referralCode': referralCode,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    id: json['id'] as String? ?? '',
    name: json['name'] as String,
    email: json['email'] as String,
    profileImageUrl: json['profileImageUrl'] as String,
    membershipStatus: json['membershipStatus'] as String? ?? 'Member',
    kycStatus: json['kycStatus'] as String? ?? 'Pending',
    booksRented: json['booksRented'] as int? ?? 0,
    booksListed: json['booksListed'] as int? ?? 0,
    totalSaved: (json['totalSaved'] as num?)?.toDouble() ?? 0.0,
    notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
    darkModeEnabled: json['darkModeEnabled'] as bool? ?? false,
    mobile: json['mobile'] as String? ?? '',
    roleName: json['roleName'] as String? ?? '',
    roleId: json['roleId'] as int?,
    referralCode: json['referralCode'] as String? ?? '',
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfile &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          email == other.email &&
          profileImageUrl == other.profileImageUrl &&
          membershipStatus == other.membershipStatus &&
          kycStatus == other.kycStatus &&
          booksRented == other.booksRented &&
          booksListed == other.booksListed &&
          totalSaved == other.totalSaved &&
          notificationsEnabled == other.notificationsEnabled &&
          darkModeEnabled == other.darkModeEnabled &&
          mobile == other.mobile &&
          roleName == other.roleName &&
          roleId == other.roleId &&
          referralCode == other.referralCode;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    email,
    profileImageUrl,
    membershipStatus,
    kycStatus,
    booksRented,
    booksListed,
    totalSaved,
    notificationsEnabled,
    darkModeEnabled,
    mobile,
    roleName,
    roleId,
    referralCode,
  );
}
