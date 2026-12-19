import '../../../../core/errors/app_failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';

/// Live fulfillment & rental request tracking snapshot from `GET /api/RentRequest/my-orders`.
class RentRequestOrderTracking {
  final int? orderId;
  final String orderNo;
  final int? orderStatusId;
  final String? modeName;
  final String? hubName;
  final String? hubAddress;
  final DateTime? deliveredDate;
  final DateTime? returnedDate;
  final String? refundState;
  final double? refundAmount;
  final String? listerName;
  final int? latestRequestStatus;
  final String? latestEventCode;
  final String? latestEventText;

  const RentRequestOrderTracking({
    this.orderId,
    required this.orderNo,
    this.orderStatusId,
    this.modeName,
    this.hubName,
    this.hubAddress,
    this.deliveredDate,
    this.returnedDate,
    this.refundState,
    this.refundAmount,
    this.listerName,
    this.latestRequestStatus,
    this.latestEventCode,
    this.latestEventText,
  });

  bool get isCancelledOrClosed {
    if (orderStatusId == 6) return true;
    if (latestRequestStatus == 3 || latestRequestStatus == 4) return true;
    final code = latestEventCode?.toUpperCase() ?? '';
    return code == 'CANCELLED' || code == 'EXPIRED' || code == 'REJECTED';
  }

  bool get isReturnedOrCompleted {
    if (returnedDate != null) return true;
    final code = latestEventCode?.toUpperCase() ?? '';
    return code == 'RETURNED' || code == 'COMPLETED';
  }

  String? get readableStatus {
    if (isReturnedOrCompleted) return 'Returned';
    if (deliveredDate != null || orderStatusId == 5) return 'Delivered';
    final code = latestEventCode?.toUpperCase() ?? '';
    switch (code) {
      case 'CANCELLED':
        return 'Cancelled';
      case 'EXPIRED':
        return 'Expired';
      case 'REJECTED':
        return 'Rejected';
      case 'READY':
        return latestEventText ?? 'Out for delivery';
      case 'ACCEPTED':
        return 'Accepted (${modeName ?? 'Pending dispatch'})';
      case 'REQUESTED':
        return listerName != null
            ? 'Awaiting $listerName'
            : 'Pending lister approval';
    }
    return latestEventText;
  }

  static RentRequestOrderTracking? fromJson(Map<String, dynamic> json) {
    final orderNo = _readStr(json, const ['orderNo', 'orderNumber']);
    if (orderNo == null) return null;

    final requests = _readMapList(json['requests']);
    final events = _readMapList(json['events']);

    final latestReq = requests.isNotEmpty ? requests.last : null;
    final latestEv = events.isNotEmpty ? events.last : null;

    final deliveredRaw = _readStr(json, const ['deliveredDate']);
    final returnedRaw = _readStr(json, const ['returnedDate']);

    return RentRequestOrderTracking(
      orderId: _readInt(json, const ['orderId', 'id']),
      orderNo: orderNo,
      orderStatusId: _readInt(json, const ['orderStatusId']),
      modeName: _readStr(json, const ['modeName', 'modeCode']) ??
          (latestReq != null
              ? _readStr(latestReq, const ['chosenModeName', 'originalMode'])
              : null),
      hubName: _readStr(json, const ['hubName']),
      hubAddress: _readStr(json, const ['hubAddress']),
      deliveredDate: deliveredRaw != null ? DateTime.tryParse(deliveredRaw) : null,
      returnedDate: returnedRaw != null ? DateTime.tryParse(returnedRaw) : null,
      refundState: _readStr(json, const ['refundState']),
      refundAmount: _readDouble(json, const ['refundAmount']),
      listerName: latestReq != null
          ? _readStr(latestReq, const ['listerName'])
          : null,
      latestRequestStatus:
          latestReq != null ? _readInt(latestReq, const ['status']) : null,
      latestEventCode:
          latestEv != null ? _readStr(latestEv, const ['eventCode']) : null,
      latestEventText:
          latestEv != null ? _readStr(latestEv, const ['eventText']) : null,
    );
  }

  static List<Map<String, dynamic>> _readMapList(dynamic raw) {
    if (raw is List) return raw.whereType<Map<String, dynamic>>().toList();
    return const [];
  }

  static String? _readStr(Map<String, dynamic> json, List<String> keys) {
    for (final k in keys) {
      final v = json[k];
      if (v is String && v.trim().isNotEmpty) return v.trim();
    }
    return null;
  }

  static int? _readInt(Map<String, dynamic> json, List<String> keys) {
    for (final k in keys) {
      final v = json[k];
      if (v is num) return v.toInt();
      if (v is String) {
        final parsed = int.tryParse(v.trim());
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  static double? _readDouble(Map<String, dynamic> json, List<String> keys) {
    for (final k in keys) {
      final v = json[k];
      if (v is num) return v.toDouble();
      if (v is String) {
        final parsed = double.tryParse(v.trim());
        if (parsed != null) return parsed;
      }
    }
    return null;
  }
}

/// Fetches `GET /api/RentRequest/my-orders` indexed by normalized `orderNo`.
class RentRequestOrderHelper {
  final ApiClient _apiClient;

  const RentRequestOrderHelper(this._apiClient);

  Future<Map<String, RentRequestOrderTracking>> fetchByOrderNoOptional() async {
    final result = await _apiClient.get<Map<String, RentRequestOrderTracking>>(
      endpoint: ApiEndpoints.rentRequestMyOrders,
      parser: (data) {
        final List<Map<String, dynamic>> rawList;
        if (data is List) {
          rawList = data.whereType<Map<String, dynamic>>().toList();
        } else if (data is Map<String, dynamic>) {
          final inner = data['orders'] ?? data['items'] ?? data['data'];
          rawList = inner is List
              ? inner.whereType<Map<String, dynamic>>().toList()
              : const [];
        } else {
          rawList = const [];
        }

        final map = <String, RentRequestOrderTracking>{};
        for (final row in rawList) {
          final parsed = RentRequestOrderTracking.fromJson(row);
          if (parsed != null) {
            map[parsed.orderNo.trim().toLowerCase()] = parsed;
          }
        }
        return map;
      },
    );

    return result.fold(
      onSuccess: (map) => map,
      onFailure: (message, ex) {
        final failure = AppFailure.fromResult(message, ex);
        if (failure is ServerFailure && failure.statusCode == 401) {
          throw failure;
        }
        return const <String, RentRequestOrderTracking>{};
      },
    );
  }
}
