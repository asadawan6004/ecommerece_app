import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product_model.dart';

class FavoritesNotifier extends StateNotifier<List<ProductModel>> {
  FavoritesNotifier() : super([]) {
    _loadFavoritesFromFirebase();
  }
  void replaceFavorites(List<ProductModel> newItems) {
    state = newItems;
  }

  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  Future<void> _loadFavoritesFromFirebase() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final snapshot = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .get();

    final products = snapshot.docs
        .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
        .toList();

    state = products;
  }

  Future<void> toggleFavorite(ProductModel product) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final favRef = _firestore
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc(product.id);

    if (state.any((item) => item.id == product.id)) {
      // Remove from local + Firebase
      state = state.where((item) => item.id != product.id).toList();
      await favRef.delete();
    } else {
      // Add to local + Firebase
      state = [...state, product];
      await favRef.set(product.toMap());
    }
  }

  bool isFavorite(ProductModel product) {
    return state.any((item) => item.id == product.id);
  }
}

final favoritesProvider =
StateNotifierProvider<FavoritesNotifier, List<ProductModel>>(
        (ref) => FavoritesNotifier());
