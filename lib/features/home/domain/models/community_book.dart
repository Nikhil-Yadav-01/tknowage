class CommunityBook {
  final String title;
  final String author;
  final String owner;
  final String initials;
  final String price;
  final String imageUrl;

  const CommunityBook({
    required this.title,
    required this.author,
    required this.owner,
    required this.initials,
    required this.price,
    required this.imageUrl,
  });

  CommunityBook copyWith({
    String? title,
    String? author,
    String? owner,
    String? initials,
    String? price,
    String? imageUrl,
  }) {
    return CommunityBook(
      title: title ?? this.title,
      author: author ?? this.author,
      owner: owner ?? this.owner,
      initials: initials ?? this.initials,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'author': author,
    'owner': owner,
    'initials': initials,
    'price': price,
    'imageUrl': imageUrl,
  };

  factory CommunityBook.fromJson(Map<String, dynamic> json) => CommunityBook(
    title: json['title'] as String,
    author: json['author'] as String,
    owner: json['owner'] as String,
    initials: json['initials'] as String,
    price: json['price'] as String,
    imageUrl: json['imageUrl'] as String,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CommunityBook &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          author == other.author &&
          owner == other.owner &&
          initials == other.initials &&
          price == other.price &&
          imageUrl == other.imageUrl;

  @override
  int get hashCode =>
      Object.hash(title, author, owner, initials, price, imageUrl);
}
