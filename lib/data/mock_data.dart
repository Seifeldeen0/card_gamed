import 'package:material_ui/material_ui.dart';
import '../models/brand.dart';
import '../models/game.dart';

class MockData {
  static const List<Brand> brands = [
    Brand(
      id: 'b1', name: '2ool Ameem', tagline: 'friendly games for all.', 
      primaryColor: Color(0xFF8B5CF6),
      imageUrl: 'https://mir-s3-cdn-cf.behance.net/projects/404/abf421137934691.Y3JvcCwxMjAwLDkzOCwwLDgz.jpg',
    ),
    Brand(
      id: 'b2', name: 'Nile Play', tagline: 'Nile-sized ambition.', 
      primaryColor: Color(0xFF3DD9EB),
      imageUrl: 'https://images.unsplash.com/photo-1606167668584-78701c57f13d?q=80&w=600&auto=format&fit=crop',
    ),
    Brand(
      id: 'b3', name: 'Cairo Cardz', tagline: 'Fast cards, faster laughs.', 
      primaryColor: Color(0xFFFF4D8D),
      imageUrl: 'https://images.unsplash.com/photo-1541278107931-e006523892df?q=80&w=600&auto=format&fit=crop',
    ),
    Brand(
      id: 'b4', name: 'Pyramid Party', tagline: 'Party games like monuments.', 
      primaryColor: Color(0xFFFF7A00),
      imageUrl: 'https://images.unsplash.com/photo-1585504198199-20277593b94f?q=80&w=600&auto=format&fit=crop',
    ),
  ];

  static const List<Game> games = [
    Game(
      id: 'g1', brandId: 'b1', title: '2ool aw e3ml', description: 'Truth/Dare.', 
      price: 850, minPlayers: 2, maxPlayers: 6, minAge: 12, playtime: '60-180m', category: 'Strategy', 
      keywords: ['2ool', 'e3ml', '2ool Ameem' , 'truth', 'dare' , 'Malek','matzaalsh'], artColor: '8B5CF6',
      imageUrl: 'https://2oolameme.com/cdn/shop/files/IMG_4836.jpg?v=1716284453',
    ),
    Game(
      id: 'g2', brandId: 'b1', title: 'wala3a', description: 'Sure about your friends?', 
      price: 450, minPlayers: 2, maxPlayers: 6, minAge: 8, playtime: '60-120m', category: 'Strategy', 
      keywords: ['wal3a', 'wala3a', '2ool', 'ameem'], artColor: 'D4FF3A',
      imageUrl: 'https://2oolameme.com/cdn/shop/products/1673389651c1ab88034365f1f5cc1077.png?v=1716284311&width=2000',
    ),
    Game(
      id: 'g3', brandId: 'b2', title: 'Nile Quest', description: 'Sail the Nile and collect artifacts.', 
      price: 620, minPlayers: 2, maxPlayers: 4, minAge: 10, playtime: '60-90m', category: 'Adventure', 
      keywords: ['nile', 'adventure', 'egypt'], artColor: '3DD9EB',
      imageUrl: 'https://images.unsplash.com/photo-1606167668584-78701c57f13d?q=80&w=600&auto=format&fit=crop',
    ),
    Game(
      id: 'g4', brandId: 'b3', title: 'Kotshina', description: 'Hilarious quick matching card game.', 
      price: 180, minPlayers: 3, maxPlayers: 8, minAge: 8, playtime: '15-30m', category: 'Party', 
      keywords: ['kotshina', 'party', 'cards'], artColor: 'FF4D8D',
      imageUrl: 'https://images.unsplash.com/photo-1541278107931-e006523892df?q=80&w=600&auto=format&fit=crop',
    ),
    Game(
      id: 'g5', brandId: 'b4', title: 'Pyramid Rush', description: 'Stack, race, and sabotage.', 
      price: 340, minPlayers: 2, maxPlayers: 6, minAge: 7, playtime: '20-40m', category: 'Party', 
      keywords: ['pyramid', 'party', 'chaos'], artColor: 'FF7A00',
      imageUrl: 'https://images.unsplash.com/photo-1585504198199-20277593b94f?q=80&w=600&auto=format&fit=crop',
    ),
  ];

  static Brand brandById(String id) => brands.firstWhere((b) => b.id == id);
  static List<Game> gamesForBrand(String brandId) => games.where((g) => g.brandId == brandId).toList();
  static const List<String> categories = ['All', 'Strategy', 'Party', 'Adventure'];
}