import 'cart_item.dart';

class CartFeedData {
  final List<CartItem> items;
  final double deliveryFee;
  final double discount;
  final Set<String> updatingItemIds;

  const CartFeedData({
    this.items = const [],
    this.deliveryFee = 0.0,
    this.discount = 0.0,
    this.updatingItemIds = const {},
  });

  bool isItemUpdating(String itemId) => updatingItemIds.contains(itemId);

  bool get isEmpty => items.isEmpty;
  bool get isNotEmpty => items.isNotEmpty;

  List<CartItem> get outOfStockItems =>
      items.where((item) => item.isOutOfStock).toList();
  List<CartItem> get insufficientStockItems =>
      items.where((item) => item.exceedsAvailableStock).toList();
  List<CartItem> get stockIssueItems =>
      items.where((item) => item.hasStockIssue).toList();
  bool get hasOutOfStockItems => items.any((item) => item.isOutOfStock);
  bool get hasStockIssue => items.any((item) => item.hasStockIssue);

  int get itemCount => items.fold<int>(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      items.fold<double>(0.0, (sum, item) => sum + item.itemTotal);

  double get total {
    final computed = subtotal + deliveryFee - discount;
    return computed < 0.0 ? 0.0 : computed;
  }

  String get formattedSubtotal => '₹${subtotal.toInt()}';
  String get formattedDeliveryFee =>
      deliveryFee == 0.0 ? 'FREE' : '₹${deliveryFee.toInt()}';
  String get formattedDiscount => '₹${discount.toInt()}';
  String get formattedTotal => '₹${total.toInt()}';

  CartFeedData copyWith({
    List<CartItem>? items,
    double? deliveryFee,
    double? discount,
    Set<String>? updatingItemIds,
  }) {
    return CartFeedData(
      items: items ?? this.items,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      discount: discount ?? this.discount,
      updatingItemIds: updatingItemIds ?? this.updatingItemIds,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'items': items.map((i) => i.toJson()).toList(),
      'deliveryFee': deliveryFee,
      'discount': discount,
    };
  }

  factory CartFeedData.fromJson(Map<String, dynamic> json) {
    return CartFeedData(
      items: (json['items'] as List<dynamic>?)
              ?.map((e) => CartItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      deliveryFee: (json['deliveryFee'] as num?)?.toDouble() ?? 0.0,
      discount: (json['discount'] as num?)?.toDouble() ?? 0.0,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CartFeedData &&
          runtimeType == other.runtimeType &&
          deliveryFee == other.deliveryFee &&
          discount == other.discount &&
          _setEquals(updatingItemIds, other.updatingItemIds) &&
          _listEquals(items, other.items);

  @override
  int get hashCode => Object.hash(
        Object.hashAll(items),
        deliveryFee,
        discount,
        Object.hashAll(updatingItemIds),
      );

  static bool _setEquals<T>(Set<T> a, Set<T> b) =>
      a.length == b.length && a.containsAll(b);

  static bool _listEquals(List<CartItem> a, List<CartItem> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
