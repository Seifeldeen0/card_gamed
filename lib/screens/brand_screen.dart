import 'package:flutter/material.dart';
import '../models/brand.dart';
import '../data/mock_data.dart';
import '../widgets/game_card.dart';
import '../widgets/cart_icon_button.dart'; 
import 'game_details_screen.dart';

class BrandScreen extends StatefulWidget {
  final Brand brand;
  const BrandScreen({super.key, required this.brand});
  @override
  State<BrandScreen> createState() => _BrandScreenState();
}

class _BrandScreenState extends State<BrandScreen> {
  String _cat = 'All';

  @override
  Widget build(BuildContext context) {
    final games = _cat == 'All' ? MockData.gamesForBrand(widget.brand.id) : MockData.gamesForBrand(widget.brand.id).where((g) => g.category == _cat).toList();
    
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.brand.name),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: CartIconButton(),
          )
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: MockData.categories.map((c) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(c),
                  selected: _cat == c,
                  onSelected: (v) => setState(() => _cat = c),
                ),
              )).toList(),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: games.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.75,
              ),
              itemBuilder: (context, i) => GameCard(
                game: games[i],
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GameDetailsScreen(game: games[i]))),
              ),
            ),
          )
        ],
      ),
    );
  }
}