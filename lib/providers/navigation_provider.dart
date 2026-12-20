import 'package:material_ui/material_ui.dart';

class NavigationProvider extends ChangeNotifier {
  int _currentIndex = 0;
  final GlobalKey<NavigatorState> homeNavigatorKey = GlobalKey<NavigatorState>();

  int get currentIndex => _currentIndex;

  void setIndex(int index) {
    if (_currentIndex == index) {
      if (index == 0) {
        homeNavigatorKey.currentState?.popUntil((route) => route.isFirst);
      }
      return;
    }
    _currentIndex = index;
    notifyListeners();
  }
}
