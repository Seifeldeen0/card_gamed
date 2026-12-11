import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/search_provider.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';

class SmartSearchBar extends StatelessWidget {
  const SmartSearchBar({super.key});

  @override
  Widget build(BuildContext context) {
    final search = context.watch<SearchProvider>();
    return Column(
      children: [
        Container(
          decoration: brutBox(color: Colors.white, radius: 18, shadowOffset: const Offset(3, 3)),
          child: TextField(
            onChanged: search.updateQuery,
            decoration: const InputDecoration(
              hintText: 'Search games, brands...',
              prefixIcon: Icon(Icons.search),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        if (search.results.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.all(10),
            decoration: brutBox(color: Colors.white, radius: 16, shadowOffset: const Offset(3, 3)),
            child: Column(
              children: search.results.map((entry) {
                final game = entry.game;
                return ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      game.imageUrl,
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(width: 40, height: 40, color: AppColors.cream),
                    ),
                  ),
                  title: Text(game.title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                  subtitle: Text('EGP ${game.price.toStringAsFixed(0)}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.add, color: AppColors.charcoal),
                    onPressed: () => context.read<CartProvider>().add(game),
                  ),
                );
              }).toList(),
            ),
          )
      ],
    );
  }
}