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
    final currentIndex = context.watch<NavigationProvider>().currentIndex;

    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: const [
          HomeScreen(),
          CartScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: const AnimatedBottomFooter(),
    );
  }
}
