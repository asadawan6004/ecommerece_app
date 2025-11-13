import 'package:fanatsyart/screens/home/favourite_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/product_model.dart';
import '../../models/cart_item.dart';
import '../../utils/app_colors.dart';
import '../home/home_screen.dart';
import '../profile/profile_screen.dart';
import '../cart/cart_screen.dart';
import '../../providers/cart_provider.dart';
import '../../providers/favourite_provider.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  int _selectedIndex = 0;
  final user = FirebaseAuth.instance.currentUser;

  final List<Widget> _screens = const [
    HomeScreen(),
    FavoritesScreen(),
    CartScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    if (user == null) return;

    final cartRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .collection('cart');

    final favRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .collection('favorites');

    final cartSnapshot = await cartRef.get();
    final favSnapshot = await favRef.get();

    // Load cart items from Firestore
    final cartItems = cartSnapshot.docs.map((doc) {
      final data = doc.data();
      return CartItem(
        product: ProductModel(
          id: data['id'],
          name: data['name'],
          imageasset: data['imageasset'],
          category: data['category'] ?? '',
          price: (data['price'] ?? 0).toDouble(),
          description: data['description'] ?? '',
        ),
        quantity: data['quantity'] ?? 1,
      );
    }).toList();

    // Load favorites from Firestore
    final favItems = favSnapshot.docs.map((doc) {
      final data = doc.data();
      return ProductModel(
        id: data['id'],
        name: data['name'],
        imageasset: data['imageasset'],
        category: data['category'] ?? '',
        price: (data['price'] ?? 0).toDouble(),
        description: data['description'] ?? '',
      );
    }).toList();

    // Update providers
    ref.read(cartProvider.notifier).replaceCart(cartItems);
    ref.read(favoritesProvider.notifier).replaceFavorites(favItems);
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cartItems = ref.watch(cartProvider).items;

    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Container(
          height: 65,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home, 0, 'Home'),
              _buildNavItem(Icons.favorite, 1, 'Favourite'),
              _buildCartNavItem(Icons.shopping_cart, 2, 'Cart', cartItems.length),
              _buildNavItem(Icons.person, 3, 'Profile'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, int index, String label) {
    bool isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryColor.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? AppColors.primaryColor : Colors.grey, size: isSelected ? 28 : 24),
            const SizedBox(width: 6),
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              child: Text(
                isSelected ? label : '',
                style: TextStyle(color: AppColors.primaryColor, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartNavItem(IconData icon, int index, String label, int itemCount) {
    bool isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _buildNavItem(icon, index, label),
          if (itemCount > 0)
            Positioned(
              right: 0,
              top: -5,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                child: Center(
                  child: Text(
                    itemCount.toString(),
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
