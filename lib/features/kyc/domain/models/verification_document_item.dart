/// Represents an official government verification document option.
class VerificationDocumentItem {
  final String id;
  final String title;
  final String subtitle;
  final String iconKey;
  final bool isAvailable;

  const VerificationDocumentItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.iconKey,
    this.isAvailable = true,
  });

  VerificationDocumentItem copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? iconKey,
    bool? isAvailable,
  }) {
    return VerificationDocumentItem(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      iconKey: iconKey ?? this.iconKey,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VerificationDocumentItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          subtitle == other.subtitle &&
          iconKey == other.iconKey &&
          isAvailable == other.isAvailable;

  @override
  int get hashCode =>
      id.hashCode ^
      title.hashCode ^
      subtitle.hashCode ^
      iconKey.hashCode ^
      isAvailable.hashCode;
}

/// Feed data encapsulating the list of verification documents and selection state.
class VerificationDocumentFeedData {
  final List<VerificationDocumentItem> documents;
  final String? selectedDocumentId;
  final String disclaimerText;

  const VerificationDocumentFeedData({
    required this.documents,
    this.selectedDocumentId,
    this.disclaimerText = 'Your documents are handled securely',
  });

  bool get hasSelectedDocument =>
      selectedDocumentId != null && selectedDocumentId!.isNotEmpty;

  VerificationDocumentFeedData copyWith({
    List<VerificationDocumentItem>? documents,
    String? selectedDocumentId,
    String? disclaimerText,
  }) {
    return VerificationDocumentFeedData(
      documents: documents ?? this.documents,
      selectedDocumentId: selectedDocumentId ?? this.selectedDocumentId,
      disclaimerText: disclaimerText ?? this.disclaimerText,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VerificationDocumentFeedData &&
          runtimeType == other.runtimeType &&
          selectedDocumentId == other.selectedDocumentId &&
          disclaimerText == other.disclaimerText;

  @override
  int get hashCode => selectedDocumentId.hashCode ^ disclaimerText.hashCode;
}
