import 'package:material_ui/material_ui.dart';
import '../data/mock_data.dart';
import '../theme/app_theme.dart';
import '../widgets/smart_search_bar.dart';
import '../widgets/switch_account_button.dart';
import '../widgets/brand_card.dart';
import '../widgets/cart_icon_button.dart';
import '../widgets/theme_toggle_button.dart';
import 'brand_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headingColor =
        isDark ? AppColors.darkTextPrimary : AppColors.charcoal;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'CARD_GAMED',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 24,
                        color: headingColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const ThemeToggleButton(),
                  const SizedBox(width: 10),
                  const SwitchAccountButton(),
                  const SizedBox(width: 10),
                  const CartIconButton(),
                ],
              ),
              const SizedBox(height: 20),
              const SmartSearchBar(),
              const SizedBox(height: 30),
              Text(
                'SHOP BRANDS',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  color: headingColor,
                ),
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: MockData.brands.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.1,
                ),
                itemBuilder: (context, index) {
                  final brand = MockData.brands[index];
                  return BrandCard(
                    brand: brand,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BrandScreen(brand: brand),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
