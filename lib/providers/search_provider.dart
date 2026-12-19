import 'package:material_ui/material_ui.dart';
import '../data/mock_data.dart';
import '../models/game.dart';

class ScoredGame {
  final Game game;
  final double score;
  ScoredGame(this.game, this.score);
}

class SearchProvider extends ChangeNotifier {
  String _query = '';
  String get query => _query;

  void updateQuery(String q) {
    _query = q;
    notifyListeners();
  }

  List<ScoredGame> get results {
    if (_query.trim().isEmpty) return [];
    final q = _query.toLowerCase().trim();
    final scored = <ScoredGame>[];

    for (final game in MockData.games) {
      double score = 0;
      
      // Check Title
      if (game.title.toLowerCase().contains(q)) score += 100;
      
      // Check Keywords (FIXED: Added .toLowerCase() here)
      if (game.keywords.any((k) => k.toLowerCase().contains(q))) score += 50;
      
      // Semantic Match (Monopoly -> Bank El Haz)
      if (q == 'monopoly' && game.keywords.contains('monopoly')) score += 30;
      if (q == 'bank' && game.title == 'Bank El Haz') score += 100;

      if (score > 0) scored.add(ScoredGame(game, score));
    }

    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored;
  }
}