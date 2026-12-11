import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/game.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/cart_icon_button.dart';

class GameDetailsScreen extends StatefulWidget {
  final Game game;
  const GameDetailsScreen({super.key, required this.game});

  @override
  State<GameDetailsScreen> createState() => _GameDetailsScreenState();
}

class _GameDetailsScreenState extends State<GameDetailsScreen> {
  bool _isAdded = false;

  void _handleAddToCart() {
    context.read<CartProvider>().add(widget.game);
    setState(() => _isAdded = true);
    
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _isAdded = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.game.title),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: CartIconButton(),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 250, 
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.charcoal, width: 3),
                boxShadow: const [BoxShadow(color: AppColors.charcoal, offset: Offset(4, 4))],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(21),
                child: Image.network(
                  widget.game.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(color: AppColors.cream),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(widget.game.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                Text('EGP ${widget.game.price.toStringAsFixed(0)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.purple)),
              ],
            ),
            const SizedBox(height: 10),
            Text('${widget.game.playersLabel} Players • Age ${widget.game.minAge}+ • ${widget.game.playtime}'),
            const SizedBox(height: 20),
            const Text('Description', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
            const SizedBox(height: 8),
            Text(widget.game.description, style: const TextStyle(fontSize: 15)),
            const Spacer(),
            
            GestureDetector(
              onTap: _handleAddToCart,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutBack,
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: brutBox(
                  color: _isAdded ? AppColors.purple : AppColors.lime, 
                  radius: 16,
                  borderColor: _isAdded ? AppColors.lime : AppColors.charcoal, // FIXED HERE
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: _isAdded 
                        ? const Icon(Icons.check_circle, color: Colors.white, key: ValueKey('check'))
                        : const Icon(Icons.add_shopping_cart, color: AppColors.charcoal, key: ValueKey('cart')),
                    ),
                    const SizedBox(width: 8),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Text(
                        _isAdded ? 'ADDED TO CART!' : 'ADD TO CART',
                        key: ValueKey(_isAdded),
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: _isAdded ? Colors.white : AppColors.charcoal,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}