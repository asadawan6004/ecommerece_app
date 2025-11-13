import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/cart_provider.dart';
import '../../utils/app_colors.dart';
import '../paymentpage/payment_screen.dart';
import '../paymentpage/payment_success_screen.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final _formKey = GlobalKey<FormState>();
  bool _isLoading = true;

  // Controllers for editable fields
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchUserData();
  }

  Future<void> fetchUserData() async {
    final user = _auth.currentUser;
    if (user != null) {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        _nameController.text = data['name'] ?? '';
        _phoneController.text = data['phone'] ?? '';
        _addressController.text = data['address'] ?? '';
        _cityController.text = data['city'] ?? '';
        _countryController.text = data['country'] ?? '';
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _updateDeliveryDetails() async {
    if (!_formKey.currentState!.validate()) return;

    final user = _auth.currentUser;
    if (user != null) {
      await _firestore.collection('users').doc(user.uid).update({
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'address': _addressController.text.trim(),
        'city': _cityController.text.trim(),
        'country': _countryController.text.trim(),
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Delivery details updated")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    double subtotal = cart.items.fold(
        0, (sum, item) => sum + (item.product.price * item.quantity));
    double tax = subtotal * 0.05; // example 5% tax
    double total = subtotal + tax;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: const Text("Checkout"),
        backgroundColor: AppColors.primaryColor,
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : cart.items.isEmpty
          ? const Center(child: Text("Your cart is empty"))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Editable Delivery Details
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Delivery Details",
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(_nameController, "Name"),
                      _buildTextField(_phoneController, "Phone"),
                      _buildTextField(_addressController, "Address"),
                      _buildTextField(_cityController, "City"),
                      _buildTextField(_countryController, "Country"),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _updateDeliveryDetails,
                          child: const Text("Update"),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Cart Items
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cart.items.length,
              itemBuilder: (context, index) {
                final item = cart.items[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        item.product.imageasset,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: Text(item.product.name),
                    subtitle: Text(
                        "${item.quantity} x \$${item.product.price}"),
                    trailing: Text(
                        "\$${(item.product.price * item.quantity).toStringAsFixed(2)}"),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),

            // Order Summary
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildSummaryRow("Subtotal", subtotal),
                    _buildSummaryRow("Tax (5%)", tax),
                    const Divider(thickness: 1),
                    _buildSummaryRow("Total", total, isTotal: true),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Place Order Button
            ElevatedButton(
              onPressed: () async {
                if (!_formKey.currentState!.validate()) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Please fill all fields correctly.")),
                  );
                  return;
                }

                final user = FirebaseAuth.instance.currentUser;
                final cart = ref.read(cartProvider);

                if (user != null && cart.items.isNotEmpty) {
                  // Save order in Firestore
                  final orderRef = FirebaseFirestore.instance
                      .collection('orders')
                      .doc(user.uid)
                      .collection('userOrders')
                      .doc();

                  await orderRef.set({
                    'orderId': orderRef.id,
                    'userId': user.uid,
                    'items': cart.items
                        .map((e) => {
                      'name': e.product.name,
                      'price': e.product.price,
                      'quantity': e.quantity,
                      'image': e.product.imageasset,
                    })
                        .toList(),
                    'total': cart.items
                        .fold(0.0, (sum, e) => sum + (e.product.price * e.quantity)),
                    'timestamp': FieldValue.serverTimestamp(),
                    'status': 'Pending',
                  });

                  // Navigate to PaymentScreen with the total amount
                  final totalAmount =
                  cart.items.fold(0.0, (sum, e) => sum + (e.product.price * e.quantity));

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PaymentScreen(amount: totalAmount),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Your cart is empty.")),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                "Proceed to Payment",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            )



          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(
        controller: controller,
        validator: (v) => v == null || v.isEmpty ? "Enter $hint" : null,
        decoration: InputDecoration(
          labelText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, double amount, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
                fontSize: isTotal ? 18 : 16,
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal),
          ),
          Text(
            "\$${amount.toStringAsFixed(2)}",
            style: TextStyle(
                fontSize: isTotal ? 18 : 16,
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal),
          ),
        ],
      ),
    );
  }
}
