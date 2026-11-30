enum DashboardItemType { rented, active, listed, earnings, wishlist, quota }

class DashboardItem {
  final String title;
  final String value;
  final DashboardItemType type;

  const DashboardItem({
    required this.title,
    required this.value,
    this.type = DashboardItemType.rented,
  });

  DashboardItem copyWith({
    String? title,
    String? value,
    DashboardItemType? type,
  }) {
    return DashboardItem(
      title: title ?? this.title,
      value: value ?? this.value,
      type: type ?? this.type,
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'value': value,
    'type': type.name,
  };

  factory DashboardItem.fromJson(Map<String, dynamic> json) {
    return DashboardItem(
      title: json['title'] as String,
      value: json['value'] as String,
      type: DashboardItemType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => DashboardItemType.rented,
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DashboardItem &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          value == other.value &&
          type == other.type;

  @override
  int get hashCode => Object.hash(title, value, type);
}
