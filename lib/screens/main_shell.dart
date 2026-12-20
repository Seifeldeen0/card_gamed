import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/navigation_provider.dart';
import '../widgets/animated_bottom_footer.dart';
import 'home_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavigationProvider>();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (nav.currentIndex == 0 &&
            (nav.homeNavigatorKey.currentState?.canPop() ?? false)) {
          nav.homeNavigatorKey.currentState?.pop();
        } else if (nav.currentIndex != 0) {
          nav.setIndex(0);
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: nav.currentIndex,
          children: [
            Navigator(
              key: nav.homeNavigatorKey,
              onGenerateRoute: (_) => MaterialPageRoute(
                builder: (_) => const HomeScreen(),
              ),
            ),
            const CartScreen(),
            const ProfileScreen(),
          ],
        ),
        bottomNavigationBar: const AnimatedBottomFooter(),
      ),
    );
  }
}
