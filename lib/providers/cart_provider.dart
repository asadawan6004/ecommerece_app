// lib/providers/cart_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../models/cart_item.dart';

class CartState {
  final List<CartItem> items;

  CartState({this.items = const []});

  double get totalPrice =>
      items.fold(0.0, (sum, e) => sum + (e.product.price * e.quantity));

  int get totalItems => items.fold(0, (sum, e) => sum + e.quantity);
}

class CartNotifier extends StateNotifier<CartState> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CartNotifier() : super(CartState()) {
    _loadCartFromFirebase();
  }
  void replaceCart(List<CartItem> newItems) {
    state = CartState(items: newItems);
  }


  /// ✅ Load cart items from Firestore when user logs in
  Future<void> _loadCartFromFirebase() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final snapshot =
    await _firestore.collection('users').doc(user.uid).collection('cart').get();

    final loadedItems = snapshot.docs.map((doc) {
      final data = doc.data();
      return CartItem(
        product: ProductModel(
          id: data['id'],
          name: data['name'],
          price: (data['price'] ?? 0).toDouble(),
          imageasset: data['imageasset'] ?? '',
          description: data['description'] ?? '', category: '',
        ),
        quantity: data['quantity'] ?? 1,
      );
    }).toList();

    state = CartState(items: loadedItems);
  }

  /// ✅ Save the cart to Firestore
  Future<void> _saveCartToFirebase() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final cartRef = _firestore.collection('users').doc(user.uid).collection('cart');

    // Clear old cart
    final snapshot = await cartRef.get();
    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }

    // Add current items
    for (var item in state.items) {
      await cartRef.doc(item.product.id).set({
        'id': item.product.id,
        'name': item.product.name,
        'price': item.product.price,
        'quantity': item.quantity,
        'imageasset': item.product.imageasset,
        'description': item.product.description,
      });
    }
  }

  /// 🛒 Add a product to cart
  void addToCart(ProductModel product) async {
    final index = state.items.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      state.items[index].quantity++;
      state = CartState(items: [...state.items]);
    } else {
      state = CartState(items: [...state.items, CartItem(product: product)]);
    }
    await _saveCartToFirebase();
  }

  /// ❌ Remove product from cart
  void removeFromCart(ProductModel product) async {
    final index = state.items.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      if (state.items[index].quantity > 1) {
        state.items[index].quantity--;
        state = CartState(items: [...state.items]);
      } else {
        state = CartState(
            items: state.items.where((item) => item.product.id != product.id).toList());
      }
    }
    await _saveCartToFirebase();
  }

  /// 🧹 Clear the entire cart
  Future<void> clearCart() async {
    final user = _auth.currentUser;
    if (user != null) {
      final cartRef = _firestore.collection('users').doc(user.uid).collection('cart');
      final snapshot = await cartRef.get();
      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }
    }
    state = CartState(items: []);
  }
}

final cartProvider =
StateNotifierProvider<CartNotifier, CartState>((ref) => CartNotifier());
