import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  // The default selected method
  String _selectedMethod = 'cod'; 

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    
    return Scaffold(
      appBar: AppBar(title: const Text('CHECKOUT')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Payment Method', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            
            // CASH ON DELIVERY
            GestureDetector(
              onTap: () => setState(() => _selectedMethod = 'cod'),
              child: Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 12),
                // THIS LINE MAKES IT GREEN
                decoration: brutBox(
                  color: _selectedMethod == 'cod' ? Colors.green : Colors.white,
                ),
                child: const Row(
                  children: [
                    Icon(Icons.money, color: Colors.black),
                    SizedBox(width: 10),
                    Text('Cash on Delivery', style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),

            // CREDIT CARD
            GestureDetector(
              onTap: () => setState(() => _selectedMethod = 'card'),
              child: Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 12),
                // THIS LINE MAKES IT GREEN
                decoration: brutBox(
                  color: _selectedMethod == 'card' ? Colors.green : Colors.white,
                ),
                child: const Row(
                  children: [
                    Icon(Icons.credit_card, color: Colors.black),
                    SizedBox(width: 10),
                    Text('Credit Card', style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            
            const Spacer(),
            
            Container(
              padding: const EdgeInsets.all(16),
              decoration: brutBox(color: AppColors.lime),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total to pay', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('EGP ${cart.total.toStringAsFixed(0)}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () {
                cart.clear();
                Navigator.popUntil(context, (route) => route.isFirst);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order Placed Successfully! 🎉')));
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: brutBox(color: AppColors.charcoal),
                child: const Text('PLACE ORDER', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }
}