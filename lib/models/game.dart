class Game {
  final String id;
  final String brandId;
  final String title;
  final String description;
  final double price;
  final int minPlayers;
  final int maxPlayers;
  final int minAge;
  final String playtime;
  final String category;
  final List<String> keywords;
  final String artColor;
  final String imageUrl;

  const Game({
    required this.id,
    required this.brandId,
    required this.title,
    required this.description,
    required this.price,
    required this.minPlayers,
    required this.maxPlayers,
    required this.minAge,
    required this.playtime,
    required this.category,
    required this.keywords,
    required this.artColor,
    required this.imageUrl,
  });

  String get playersLabel => minPlayers == maxPlayers ? '$minPlayers' : '$minPlayers-$maxPlayers';
}