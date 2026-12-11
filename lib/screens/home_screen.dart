import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../widgets/smart_search_bar.dart';
import '../widgets/brand_card.dart';
import '../widgets/cart_icon_button.dart'; 
import 'brand_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('CARD_GAMED', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24)),
                  const CartIconButton(), 
                ],
              ),
              const SizedBox(height: 20),
              const SmartSearchBar(),
              const SizedBox(height: 30),
              const Text('SHOP BRANDS', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: MockData.brands.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.1,
                ),
                itemBuilder: (context, index) {
                  final brand = MockData.brands[index];
                  return BrandCard(
                    brand: brand,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BrandScreen(brand: brand))),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}