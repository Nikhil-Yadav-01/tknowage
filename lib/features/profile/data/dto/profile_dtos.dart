import '../../domain/models/billing_profile.dart';
import '../../domain/models/referral_summary.dart';

class ReferralSummaryDto {
  const ReferralSummaryDto._();

  static ReferralSummary fromJson(dynamic raw) {
    final Map<String, dynamic> map = raw is Map<String, dynamic>
        ? (raw['data'] is Map<String, dynamic>
            ? raw['data'] as Map<String, dynamic>
            : raw)
        : const <String, dynamic>{};

    final joinedRaw = map['joined'];
    final joined = <ReferredUser>[];
    if (joinedRaw is List) {
      for (final item in joinedRaw) {
        if (item is Map<String, dynamic>) {
          final rewardRaw = item['rewardAmount'] ?? item['reward'];
          joined.add(
            ReferredUser(
              name: (item['name'] ?? item['userName'] ?? 'Friend').toString(),
              joinedDate:
                  (item['joinedDate'] ?? item['createdDate'] ?? '').toString(),
              rewardAmount: rewardRaw is num
                  ? rewardRaw.toDouble()
                  : double.tryParse(rewardRaw?.toString() ?? '') ?? 0.0,
            ),
          );
        }
      }
    }

    return ReferralSummary(
      referralCode:
          (map['referralCode'] ?? map['ReferralCode'] ?? '').toString().trim(),
      totalJoined: _readInt(map['totalJoined']),
      totalReward: _readDouble(map['totalReward']),
      rewardPerSignup: _readDouble(map['rewardPerSignup']),
      joined: joined,
    );
  }

  static int _readInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _readDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }
}

class BillingProfileDto {
  const BillingProfileDto._();

  static BillingProfile fromJson(dynamic raw) {
    final Map<String, dynamic> map = raw is Map<String, dynamic>
        ? (raw['data'] is Map<String, dynamic>
            ? raw['data'] as Map<String, dynamic>
            : raw)
        : const <String, dynamic>{};

    String pick(List<String> keys) {
      for (final key in keys) {
        final v = map[key];
        if (v != null && v.toString().trim().isNotEmpty) {
          return v.toString().trim();
        }
      }
      return '';
    }

    return BillingProfile(
      businessName: pick(const ['businessName', 'BusinessName']),
      address: pick(const ['address', 'Address']),
      city: pick(const ['city', 'City']),
      pincode: pick(const ['pincode', 'Pincode']),
      stateCode: pick(const ['stateCode', 'StateCode']),
      gstin: pick(const ['gstin', 'GSTIN', 'gstNumber']),
      pan: pick(const ['pan', 'PAN', 'panNumber']),
      phone: pick(const ['phone', 'Phone', 'mobile']),
      email: pick(const ['email', 'Email']),
    );
  }

  static List<GstStateOption> parseStates(dynamic raw) {
    final dynamic source =
        raw is Map<String, dynamic> ? (raw['data'] ?? raw['states'] ?? raw) : raw;
    if (source is! List) return const <GstStateOption>[];

    final items = <GstStateOption>[];
    for (final entry in source) {
      if (entry is Map<String, dynamic>) {
        final code =
            (entry['stateCode'] ?? entry['code'] ?? entry['id'] ?? '').toString().trim();
        final name =
            (entry['stateName'] ?? entry['name'] ?? entry['title'] ?? '').toString().trim();
        if (code.isNotEmpty || name.isNotEmpty) {
          items.add(
            GstStateOption(
              code: code.isNotEmpty ? code : name,
              name: name.isNotEmpty ? name : code,
            ),
          );
        }
      }
    }
    return items;
  }
}
