import 'dart:convert';

class ProductModel {
  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String image;

  ProductModel({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.image,
  });

  // ── REST API mapping ──
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? '',
      image: json['image'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'price': price,
      'description': description,
      'category': category,
      'image': image,
    };
  }

  // ── Firestore mapping ──
  factory ProductModel.fromDoc(String docId, Map<String, dynamic> data) {
    return ProductModel(
      id: data['id'] as int? ?? 0,
      title: data['title'] as String? ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      description: data['description'] as String? ?? '',
      category: data['category'] as String? ?? '',
      image: data['image'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'price': price,
      'description': description,
      'category': category,
      'image': image,
    };
  }

  static List<ProductModel> fromJsonList(String jsonString) {
    final List<dynamic> list = jsonDecode(jsonString);
    return list.map((e) => ProductModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  static String toJsonList(List<ProductModel> products) {
    return jsonEncode(products.map((e) => e.toJson()).toList());
  }
}