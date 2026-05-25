class FavoriteItem {
  final int productId;
  final String title;
  final double price;
  final String image;
  final String category;
  final String description;

  FavoriteItem({
    required this.productId,
    required this.title,
    required this.price,
    required this.image,
    required this.category,
    required this.description,
  });

  // ── Local storage mapping ──
  factory FavoriteItem.fromJson(Map<String, dynamic> json) {
    return FavoriteItem(
      productId: json['productId'] as int,
      title: json['title'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      image: json['image'] as String? ?? '',
      category: json['category'] as String? ?? '',
      description: json['description'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'title': title,
      'price': price,
      'image': image,
      'category': category,
      'description': description,
    };
  }

  // ── Firestore mapping ──
  factory FavoriteItem.fromDoc(String docId, Map<String, dynamic> data) {
    return FavoriteItem(
      productId: data['productId'] as int? ?? 0,
      title: data['title'] as String? ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      image: data['image'] as String? ?? '',
      category: data['category'] as String? ?? '',
      description: data['description'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'title': title,
      'price': price,
      'image': image,
      'category': category,
      'description': description,
    };
  }
}