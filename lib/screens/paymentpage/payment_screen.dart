import 'package:fanatsyart/screens/paymentpage/payment_success_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../utils/app_colors.dart';

class PaymentScreen extends ConsumerStatefulWidget {
  final double amount;
  const PaymentScreen({super.key, required this.amount});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  String _selectedMethod = "Card"; // default method
  final _formKey = GlobalKey<FormState>();

  // Controllers for each payment method
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();

  final _mobileNumberController = TextEditingController();
  final _cnicController = TextEditingController();

  bool _isProcessing = false;

  void _processPayment() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isProcessing = true);

    // Simulate payment delay
    await Future.delayed(const Duration(seconds: 2));

    setState(() => _isProcessing = false);

    // Navigate to success screen
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const PaymentSuccessScreen()),
    );
  }

  Widget _buildPaymentFields() {
    switch (_selectedMethod) {
      case "Card":
        return Column(
          children: [
            _buildTextField(_cardNumberController, "Card Number", "Enter your card number"),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(_expiryController, "Expiry", "MM/YY"),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildTextField(_cvvController, "CVV", "3 digits"),
                ),
              ],
            ),
          ],
        );
      case "Easypaisa":
      case "JazzCash":
        return Column(
          children: [
            _buildTextField(_mobileNumberController, "Mobile Number", "03XXXXXXXXX"),
            _buildTextField(_cnicController, "CNIC", "12345-1234567-1"),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildTextField(TextEditingController controller, String label, String hint) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(
        controller: controller,
        validator: (v) => v == null || v.isEmpty ? "Enter $label" : null,
        keyboardType: TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: const Text("Payment Method"),
        backgroundColor: AppColors.primaryColor,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Select Payment Method",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              // Radio Buttons for Payment Method
              Column(
                children: [
                  RadioListTile(
                    value: "Card",
                    groupValue: _selectedMethod,
                    activeColor: AppColors.primaryColor,
                    onChanged: (value) => setState(() => _selectedMethod = value!),
                    title: const Text("Credit / Debit Card"),
                  ),
                  RadioListTile(
                    value: "Easypaisa",
                    groupValue: _selectedMethod,
                    activeColor: AppColors.primaryColor,
                    onChanged: (value) => setState(() => _selectedMethod = value!),
                    title: const Text("Easypaisa"),
                  ),
                  RadioListTile(
                    value: "JazzCash",
                    groupValue: _selectedMethod,
                    activeColor: AppColors.primaryColor,
                    onChanged: (value) => setState(() => _selectedMethod = value!),
                    title: const Text("JazzCash"),
                  ),
                ],
              ),

              const SizedBox(height: 10),
              _buildPaymentFields(),
              const SizedBox(height: 20),

              if (_isProcessing)
                const Center(child: CircularProgressIndicator())
              else
                ElevatedButton(
                  onPressed: _processPayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    "Pay PKR ${widget.amount.toStringAsFixed(2)}",
                    style: const TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
