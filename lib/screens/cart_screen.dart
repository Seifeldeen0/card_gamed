import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/switch_account_button.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.charcoal;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.charcoal.withValues(alpha: 0.75);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('CART'),
        actions: const [SwitchAccountButton(), SizedBox(width: 16)],
      ),
      body: cart.items.isEmpty
          ? Center(
              child: Text(
                'Cart is Empty',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: primaryText,
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: cart.items.length,
                    itemBuilder: (context, i) {
                      final item = cart.items.values.elementAt(i);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: brutBox(
                          isDark: isDark,
                          color: isDark ? AppColors.darkSurface : Colors.white,
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                item.game.imageUrl,
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                  width: 50,
                                  height: 50,
                                  color: isDark
                                      ? AppColors.darkSurfaceElevated
                                      : AppColors.cream,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.game.title,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: primaryText,
                                    ),
                                  ),
                                  Text(
                                    'EGP ${item.game.price.toStringAsFixed(0)}',
                                    style: TextStyle(color: secondaryText),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: Icon(Icons.remove, color: primaryText),
                                  onPressed: () =>
                                      cart.decrement(item.game.id),
                                ),
                                Text(
                                  '${item.quantity}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: primaryText,
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(Icons.add, color: primaryText),
                                  onPressed: () =>
                                      cart.increment(item.game.id),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurfaceElevated
                        : Colors.white,
                    border: Border(
                      top: BorderSide(
                        color:
                            isDark ? AppColors.darkBorder : AppColors.charcoal,
                        width: isDark ? 1.5 : 3,
                      ),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Subtotal',
                            style: TextStyle(color: secondaryText),
                          ),
                          Text(
                            'EGP ${cart.subtotal.toStringAsFixed(0)}',
                            style: TextStyle(color: primaryText),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Delivery',
                            style: TextStyle(color: secondaryText),
                          ),
                          Text(
                            'EGP ${cart.deliveryFee.toStringAsFixed(0)}',
                            style: TextStyle(color: primaryText),
                          ),
                        ],
                      ),
                      Divider(
                        color: isDark ? AppColors.darkBorder : Colors.black,
                        thickness: isDark ? 1.5 : 2,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: primaryText,
                            ),
                          ),
                          Text(
                            'EGP ${cart.total.toStringAsFixed(0)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: primaryText,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: () =>
                            Navigator.of(context, rootNavigator: true).push(
                          MaterialPageRoute(
                            builder: (_) => const CheckoutScreen(),
                          ),
                        ),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: brutBox(
                            isDark: isDark,
                            color: isDark ? AppColors.darkLime : AppColors.lime,
                            borderColor: isDark
                                ? AppColors.darkLime
                                : AppColors.charcoal,
                          ),
                          child: Text(
                            'CHECKOUT',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? AppColors.darkBackground
                                  : AppColors.charcoal,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
