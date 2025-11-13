import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product_model.dart';

/// Category filter state
final selectedCategoryProvider = StateProvider<String>((ref) => 'All');

/// Product provider (mock data for now)
final productProvider = FutureProvider<List<ProductModel>>((ref) async {
  await Future.delayed(const Duration(seconds: 1)); // Simulate loading
  return [
    ProductModel(
      id: '1',
      name: 'Handmade Bracelet',
      description: 'A beautifully crafted handmade bracelet with fantasy-inspired designs.',
      imageasset: 'assets/images/1.jpeg',
      price: 25.0,
      category: 'Jewelry',
    ),
    ProductModel(
      id: '2',
      name: 'Fantasy Art Mug',
      description: 'A ceramic mug with fantasy art — perfect for tea and coffee lovers!',
      imageasset: 'assets/images/2.jpeg',
      price: 15.0,
      category: 'Decor',
    ),
    ProductModel(
      id: '3',
      name: 'Magic Keychain',
      description: 'A small enchanted keychain that adds charm to your accessories.',
      imageasset: 'assets/images/3.jpeg',
      price: 10.0,
      category: 'Fashion',
    ),
    ProductModel(
      id: '4',
      name: 'Crystal Pendant',
      description: 'A handcrafted pendant that glows beautifully in natural light.',
      imageasset: 'assets/images/4.jpeg',
      price: 30.0,
      category: 'Jewelry',
    ),
  ];
});
