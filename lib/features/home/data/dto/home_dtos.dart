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

/// Book/rental item extracted from `GET /api/Order/Order/user` for Continue Reading & counts.
class HomeOrderItemDto {
  final String orderNo;
  final int listingId;
  final int? bookId;
  final String title;
  final String author;
  final String? coverImage;
  final double? price;
  final double? rentPerDay;
  final String? status;
  final String? paymentStatus;
  final String? transactionType;

  const HomeOrderItemDto({
    this.orderNo = '',
    required this.listingId,
    this.bookId,
    required this.title,
    this.author = '',
    this.coverImage,
    this.price,
    this.rentPerDay,
    this.status,
    this.paymentStatus,
    this.transactionType,
  });

  bool get isCancelledOrFailed {
    final normalizedStatus = status?.toLowerCase().trim() ?? '';
    final normalizedPay = paymentStatus?.toLowerCase().trim() ?? '';
    if (normalizedStatus.contains('cancel') ||
        normalizedStatus.contains('refund') ||
        normalizedStatus.contains('fail') ||
        normalizedStatus.contains('reject') ||
        normalizedStatus.contains('expir') ||
        normalizedStatus.contains('pending payment')) {
      return true;
    }
    return normalizedPay == 'failed' ||
        normalizedPay == 'cancelled' ||
        normalizedPay == 'refunded';
  }

  bool get isRental {
    final tx = transactionType?.toLowerCase().trim() ?? '';
    if (tx.contains('rent')) return true;
    if (tx.contains('sale') || tx.contains('buy') || tx.contains('purchase')) {
      return false;
    }
    if ((rentPerDay ?? 0) > 0) return true;
    final normalizedStatus = status?.toLowerCase().trim() ?? '';
    return normalizedStatus.contains('rent');
  }

  bool get isOngoingRental {
    if (isCancelledOrFailed) return false;
    final normalizedStatus = status?.toLowerCase().trim() ?? '';
    if (normalizedStatus.contains('return') ||
        normalizedStatus.contains('complete')) {
      return false;
    }
    if (isRental) return true;
    return normalizedStatus.contains('active') ||
        normalizedStatus.contains('ongoing') ||
        normalizedStatus.contains('deliver');
  }

  static List<HomeOrderItemDto> listFromOrderJson(Map<String, dynamic> orderJson) {
    final orderNo = _readString(
          orderJson,
          const ['orderNo', 'orderNumber', 'id', 'orderId'],
        ) ??
        '';
    final parentStatus =
        _readString(orderJson, const ['orderStatus', 'status', 'paymentStatus']);
    final parentPaymentStatus = _readString(orderJson, const ['paymentStatus']);
    final nested = orderJson['items'] ??
        orderJson['orderItems'] ??
        orderJson['books'] ??
        orderJson['OrderItems'];

    if (nested is List) {
      final results = <HomeOrderItemDto>[];
      for (final rawItem in nested) {
        if (rawItem is! Map<String, dynamic>) continue;
        final item = _fromMap(
          rawItem,
          orderNo: orderNo,
          fallbackStatus: parentStatus,
          fallbackPaymentStatus: parentPaymentStatus,
        );
        if (item.listingId > 0 || (item.bookId ?? 0) > 0 || item.title.isNotEmpty) {
          results.add(item);
        }
      }
      if (results.isNotEmpty) return results;
    }

    final single = _fromMap(
      orderJson,
      orderNo: orderNo,
      fallbackStatus: parentStatus,
      fallbackPaymentStatus: parentPaymentStatus,
    );
    if (single.listingId > 0 || single.title.isNotEmpty) {
      return [single];
    }
    return const [];
  }

  static HomeOrderItemDto _fromMap(
    Map<String, dynamic> json, {
    required String orderNo,
    String? fallbackStatus,
    String? fallbackPaymentStatus,
  }) {
    final listingId = _readInt(json, const ['listingId', 'bookListingId', 'bookId', 'id']);
    final bookId = _readInt(json, const ['bookId', 'BookId']);
    final txId = _readInt(json, const ['transactionTypeId']);
    final txName = _readString(
          json,
          const ['transactionTypeName', 'listingTypeName', 'orderType'],
        ) ??
        (txId == 2 ? 'Rent' : (txId == 1 ? 'Sale' : null));
    return HomeOrderItemDto(
      orderNo: orderNo,
      listingId: listingId,
      bookId: bookId > 0 ? bookId : null,
      title: _readString(json, const ['title', 'bookTitle', 'name']) ?? '',
      author: _readString(json, const ['author', 'authorName']) ?? '',
      coverImage: _readString(json, const ['coverImage', 'imageUrl', 'bookImage']),
      price: _readDouble(json, const ['salePrice', 'price', 'amount', 'listingPrice']),
      rentPerDay: _readDouble(json, const ['rentPerDay', 'rentPrice']),
      status: _readString(json, const ['status', 'itemStatus']) ?? fallbackStatus,
      paymentStatus:
          _readString(json, const ['paymentStatus']) ?? fallbackPaymentStatus,
      transactionType: txName,
    );
  }
}
