import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../providers/navigation_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/switch_account_button.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _selectedMethod = 'cod';
  bool _isPlacingOrder = false;

  Future<void> _placeOrder(CartProvider cart) async {
    if (_isPlacingOrder) return;

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in to place an order.')),
      );
      return;
    }

    setState(() => _isPlacingOrder = true);

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('orders')
          .add({
        'total': cart.total,
        'paymentMethod':
            _selectedMethod == 'cod' ? 'Cash on Delivery' : 'Credit Card',
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      cart.clear();
      context.read<NavigationProvider>().setIndex(0);
      Navigator.of(context, rootNavigator: true)
          .popUntil((route) => route.isFirst);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order Placed Successfully! 🎉')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to place order: $e')),
      );
    } finally {
      if (mounted) setState(() => _isPlacingOrder = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.charcoal;

    const darkSelectedGreen = Color(0xFF52A370);

    return Scaffold(
      appBar: AppBar(
        title: const Text('CHECKOUT'),
        actions: const [SwitchAccountButton(), SizedBox(width: 16)],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Payment Method',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: primaryText,
              ),
            ),
            const SizedBox(height: 10),

            _PaymentOptionTile(
              icon: Icons.money,
              label: 'Cash on Delivery',
              isSelected: _selectedMethod == 'cod',
              isDark: isDark,
              darkSelectedColor: darkSelectedGreen,
              onTap: () => setState(() => _selectedMethod = 'cod'),
            ),

            _PaymentOptionTile(
              icon: Icons.credit_card,
              label: 'Credit Card',
              isSelected: _selectedMethod == 'card',
              isDark: isDark,
              darkSelectedColor: darkSelectedGreen,
              onTap: () => setState(() => _selectedMethod = 'card'),
            ),

            const Spacer(),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: brutBox(
                isDark: isDark,
                color: isDark ? AppColors.darkLime : AppColors.lime,
                borderColor: isDark ? AppColors.darkLime : AppColors.charcoal,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total to pay',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppColors.darkBackground
                          : AppColors.charcoal,
                    ),
                  ),
                  Text(
                    'EGP ${cart.total.toStringAsFixed(0)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: isDark
                          ? AppColors.darkBackground
                          : AppColors.charcoal,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            GestureDetector(
              onTap: _isPlacingOrder ? null : () => _placeOrder(cart),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: brutBox(
                  isDark: isDark,
                  color: isDark
                      ? AppColors.darkSurfaceElevated
                      : AppColors.charcoal,
                  borderColor:
                      isDark ? AppColors.darkPurple : AppColors.charcoal,
                ),
                child: Text(
                  _isPlacingOrder ? 'PLACING ORDER...' : 'PLACE ORDER',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isDark ? AppColors.darkTextPrimary : Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentOptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final bool isDark;
  final Color darkSelectedColor;
  final VoidCallback onTap;

  const _PaymentOptionTile({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.isDark,
    required this.darkSelectedColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fillColor = isSelected
        ? (isDark ? darkSelectedColor : Colors.green)
        : (isDark ? AppColors.darkSurface : Colors.white);

    final contentColor = isSelected
        ? (isDark ? AppColors.darkBackground : Colors.black)
        : (isDark ? AppColors.darkTextPrimary : Colors.black);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: brutBox(
          isDark: isDark,
          color: fillColor,
          borderColor: isSelected && isDark
              ? darkSelectedColor
              : (isDark ? AppColors.darkBorder : AppColors.charcoal),
        ),
        child: Row(
          children: [
            Icon(icon, color: contentColor),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: contentColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}