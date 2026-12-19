import 'package:material_ui/material_ui.dart';
import '../models/game.dart';

class CartItem {
  final Game game;
  int quantity;
  CartItem({required this.game, this.quantity = 1});
  double get lineTotal => game.price * quantity;
}

class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = {};
  Map<String, CartItem> get items => _items;
  int get itemCount => _items.values.fold(0, (sum, item) => sum + item.quantity);
  double get subtotal => _items.values.fold(0.0, (sum, item) => sum + item.lineTotal);
  double get deliveryFee => _items.isEmpty ? 0 : 50;
  double get total => subtotal + deliveryFee;

  void add(Game game) {
    if (_items.containsKey(game.id)) {
      _items[game.id]!.quantity++;
    } else {
      _items[game.id] = CartItem(game: game);
    }
    notifyListeners();
  }

  void remove(String id) {
    _items.remove(id);
    notifyListeners();
  }

  void increment(String id) {
    if (_items.containsKey(id)) {
      _items[id]!.quantity++;
      notifyListeners();
    }
  }

  void decrement(String id) {
    if (_items.containsKey(id)) {
      if (_items[id]!.quantity > 1) {
        _items[id]!.quantity--;
      } else {
        _items.remove(id);
      }
      notifyListeners();
    }
  }
  
  void clear() {
    _items.clear();
    notifyListeners();
  }
}