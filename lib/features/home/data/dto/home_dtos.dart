// Home Dashboard, Orders & Reader Benefits DTOs
// Matches https://api.tknowage.in/api/ReaderDashboard/*, /api/Order/Order/user, /api/Auth/Profile

int _readInt(Map<String, dynamic> json, List<String> keys, {int fallback = 0}) {
  for (final key in keys) {
    final value = json[key];
    if (value is num) return value.toInt();
    if (value is String) {
      final parsed = int.tryParse(value.trim());
      if (parsed != null) return parsed;
    }
  }
  return fallback;
}

double? _readDouble(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is num) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value.trim());
      if (parsed != null) return parsed;
    }
  }
  return null;
}

String? _readString(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
  }
  return null;
}

class ReaderDashboardDto {
  final int totalBooksRead;
  final int activeRentals;
  final int wishlistCount;
  final String? currentTier;
  final int remainingRentalQuota;

  const ReaderDashboardDto({
    this.totalBooksRead = 0,
    this.activeRentals = 0,
    this.wishlistCount = 0,
    this.currentTier,
    this.remainingRentalQuota = 0,
  });

  factory ReaderDashboardDto.fromJson(Map<String, dynamic> json) {
    final summary = json['summary'];
    final Map<String, dynamic> merged = summary is Map<String, dynamic>
        ? {...summary, ...json}
        : json;
    return ReaderDashboardDto(
      totalBooksRead: _readInt(merged, const [
        'totalBooksRead',
        'TotalBooksRead',
        'booksRead',
        'rentedBooks',
        'totalRentals',
      ]),
      activeRentals: _readInt(merged, const ['activeRentals', 'ActiveRentals', 'ongoingRentals']),
      wishlistCount: _readInt(merged, const ['wishlistCount', 'WishlistCount', 'savedBooksCount']),
      currentTier: _readString(merged, const ['currentTier', 'CurrentTier', 'tierName', 'membershipTier']),
      remainingRentalQuota: _readInt(merged, const ['remainingRentalQuota', 'RemainingRentalQuota', 'rentalQuota']),
    );
  }
}

class MembershipBenefitItemDto {
  final String featureTitle;
  final String? iconName;
  final bool isAvailable;

  const MembershipBenefitItemDto({
    required this.featureTitle,
    this.iconName,
    this.isAvailable = true,
  });

  factory MembershipBenefitItemDto.fromJson(Map<String, dynamic> json) {
    return MembershipBenefitItemDto(
      featureTitle: json['featureTitle'] as String? ?? json['FeatureTitle'] as String? ?? '',
      iconName: json['iconName'] as String? ?? json['IconName'] as String?,
      isAvailable: json['isAvailable'] as bool? ?? true,
    );
  }
}

/// Extracted location metadata from `GET /api/Auth/Profile` when
/// `GET /api/UserAddress/get` has no separate address rows yet.
class UserProfileLocationDto {
  final String? address;
  final String? city;
  final String? state;
  final String? pincode;
  final double? latitude;
  final double? longitude;

  const UserProfileLocationDto({
    this.address,
    this.city,
    this.state,
    this.pincode,
    this.latitude,
    this.longitude,
  });

  factory UserProfileLocationDto.fromJson(Map<String, dynamic> json) {
    final nestedUser = json['user'];
    final src = nestedUser is Map<String, dynamic> ? {...nestedUser, ...json} : json;

    return UserProfileLocationDto(
      address: _readString(src, const ['address', 'addressLine1', 'street']),
      city: _readString(src, const ['city']),
      state: _readString(src, const ['state']),
      pincode: _readString(src, const ['pincode', 'postalCode']),
      latitude: _readDouble(src, const ['latitude', 'lat']),
      longitude: _readDouble(src, const ['longitude', 'lon', 'lng']),
    );
  }

  String? toDisplayLabel() {
    final cityText = city?.trim() ?? '';
    final stateText = state?.trim() ?? '';
    final addrText = address?.trim() ?? '';
    if (cityText.isNotEmpty && stateText.isNotEmpty) {
      return '$cityText, $stateText';
    }
    if (cityText.isNotEmpty) return cityText;
    if (addrText.isNotEmpty) return addrText;
    return null;
  }
}

/// Book/rental item extracted from `GET /api/Order/Order/user` for Continue Reading.
class HomeOrderItemDto {
  final int listingId;
  final int? bookId;
  final String title;
  final String author;
  final String? coverImage;
  final double? price;
  final double? rentPerDay;
  final String? status;
  final String? transactionType;

  const HomeOrderItemDto({
    required this.listingId,
    this.bookId,
    required this.title,
    this.author = '',
    this.coverImage,
    this.price,
    this.rentPerDay,
    this.status,
    this.transactionType,
  });

  bool get isOngoingRental {
    final normalizedStatus = status?.toLowerCase().trim() ?? '';
    final isClosed = normalizedStatus.contains('cancel') ||
        normalizedStatus.contains('return') ||
        normalizedStatus.contains('complete') ||
        normalizedStatus.contains('refund') ||
        normalizedStatus.contains('fail');
    if (isClosed) return false;

    final tx = transactionType?.toLowerCase().trim() ?? '';
    if (tx.contains('rent')) return true;
    if ((rentPerDay ?? 0) > 0) return true;
    return normalizedStatus.contains('active') ||
        normalizedStatus.contains('rent') ||
        normalizedStatus.contains('ongoing') ||
        normalizedStatus.contains('deliver');
  }

  static List<HomeOrderItemDto> listFromOrderJson(Map<String, dynamic> orderJson) {
    final parentStatus = _readString(orderJson, const ['status', 'orderStatus']);
    final nested = orderJson['items'] ?? orderJson['orderItems'] ?? orderJson['books'];

    if (nested is List) {
      final results = <HomeOrderItemDto>[];
      for (final rawItem in nested) {
        if (rawItem is! Map<String, dynamic>) continue;
        final item = _fromMap(rawItem, fallbackStatus: parentStatus);
        if (item.listingId > 0 && item.title.isNotEmpty) {
          results.add(item);
        }
      }
      if (results.isNotEmpty) return results;
    }

    final single = _fromMap(orderJson, fallbackStatus: parentStatus);
    if (single.listingId > 0 && single.title.isNotEmpty) {
      return [single];
    }
    return const [];
  }

  static HomeOrderItemDto _fromMap(
    Map<String, dynamic> json, {
    String? fallbackStatus,
  }) {
    final listingId = _readInt(json, const ['listingId', 'bookListingId', 'bookId', 'id']);
    final bookId = _readInt(json, const ['bookId', 'BookId']);
    return HomeOrderItemDto(
      listingId: listingId,
      bookId: bookId > 0 ? bookId : null,
      title: _readString(json, const ['title', 'bookTitle', 'name']) ?? '',
      author: _readString(json, const ['author', 'authorName']) ?? '',
      coverImage: _readString(json, const ['coverImage', 'imageUrl', 'bookImage']),
      price: _readDouble(json, const ['price', 'amount']),
      rentPerDay: _readDouble(json, const ['rentPerDay', 'rentPrice']),
      status: _readString(json, const ['status', 'itemStatus']) ?? fallbackStatus,
      transactionType: _readString(
        json,
        const ['transactionTypeName', 'listingTypeName', 'orderType'],
      ),
    );
  }
}
