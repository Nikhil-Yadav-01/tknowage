/// Pure Dart model for an invited friend entry in `GET /api/Auth/MyReferrals`.
class ReferredUser {
  final String name;
  final String joinedDate;
  final double rewardAmount;

  const ReferredUser({
    required this.name,
    this.joinedDate = '',
    this.rewardAmount = 0,
  });

  ReferredUser copyWith({
    String? name,
    String? joinedDate,
    double? rewardAmount,
  }) {
    return ReferredUser(
      name: name ?? this.name,
      joinedDate: joinedDate ?? this.joinedDate,
      rewardAmount: rewardAmount ?? this.rewardAmount,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'joinedDate': joinedDate,
        'rewardAmount': rewardAmount,
      };

  factory ReferredUser.fromJson(Map<String, dynamic> json) => ReferredUser(
        name: (json['name'] ?? json['userName'] ?? 'Friend').toString(),
        joinedDate: (json['joinedDate'] ?? json['createdDate'] ?? '').toString(),
        rewardAmount:
            (json['rewardAmount'] ?? json['reward'] as num? ?? 0).toDouble(),
      );
}

/// Pure Dart summary returned by `GET /api/Auth/MyReferrals`.
class ReferralSummary {
  final String referralCode;
  final int totalJoined;
  final double totalReward;
  final double rewardPerSignup;
  final List<ReferredUser> joined;

  const ReferralSummary({
    required this.referralCode,
    this.totalJoined = 0,
    this.totalReward = 0,
    this.rewardPerSignup = 0,
    this.joined = const <ReferredUser>[],
  });

  ReferralSummary copyWith({
    String? referralCode,
    int? totalJoined,
    double? totalReward,
    double? rewardPerSignup,
    List<ReferredUser>? joined,
  }) {
    return ReferralSummary(
      referralCode: referralCode ?? this.referralCode,
      totalJoined: totalJoined ?? this.totalJoined,
      totalReward: totalReward ?? this.totalReward,
      rewardPerSignup: rewardPerSignup ?? this.rewardPerSignup,
      joined: joined ?? this.joined,
    );
  }

  Map<String, dynamic> toJson() => {
        'referralCode': referralCode,
        'totalJoined': totalJoined,
        'totalReward': totalReward,
        'rewardPerSignup': rewardPerSignup,
        'joined': joined.map((e) => e.toJson()).toList(),
      };
}
