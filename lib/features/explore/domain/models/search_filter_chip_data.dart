/// Pure Dart domain model representing an active filter chip in search results.
class SearchFilterChipData {
  final String id;
  final String label;

  const SearchFilterChipData({required this.id, required this.label});

  SearchFilterChipData copyWith({String? id, String? label}) {
    return SearchFilterChipData(
      id: id ?? this.id,
      label: label ?? this.label,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
  };

  factory SearchFilterChipData.fromJson(Map<String, dynamic> json) =>
      SearchFilterChipData(
        id: json['id'] as String,
        label: json['label'] as String,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SearchFilterChipData &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          label == other.label;

  @override
  int get hashCode => Object.hash(id, label);
}
