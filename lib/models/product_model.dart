// lib/models/product_model.dart

class ProductModel {
  final String id;
  final String name;
  final String imageasset;   // standardized naming
  final String category;
  final double price;
  final String description;

  ProductModel({
    required this.id,
    required this.name,
    required this.imageasset,
    required this.category,
    required this.price,
    required this.description,
  });

  /// Factory constructor to create a ProductModel from a Map (e.g., Firestore)
  factory ProductModel.fromMap(Map<String, dynamic> data, String id) {
    return ProductModel(
      id: id,
      name: data['name'] ?? '',
      imageasset: data['imageUrl'] ?? data['image'] ?? '', // supports both keys
      category: data['category'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      description: data['description'] ?? '',
    );
  }

  /// Convert ProductModel to Map (e.g., for Firestore)
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'imageUrl': imageasset, // use consistent key
      'category': category,
      'price': price,
      'description': description,
    };
  }
}
