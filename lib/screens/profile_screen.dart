import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/theme_toggle_button.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    final email = auth.currentEmail ?? 'Not signed in';
    final displayName = email.contains('@')
        ? email.split('@').first
        : 'Player';

    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.charcoal;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.charcoal.withValues(alpha: 0.75);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'PROFILE',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 24,
                      color: primaryText,
                    ),
                  ),
                  const ThemeToggleButton(),
                ],
              ),
              const SizedBox(height: 24),

              // User Info Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: brutBox(
                  isDark: isDark,
                  color: isDark ? AppColors.darkSurface : Colors.white,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: brutBox(
                        isDark: isDark,
                        color: isDark ? AppColors.darkLime : AppColors.lime,
                        borderColor: isDark
                            ? AppColors.darkLime
                            : AppColors.charcoal,
                        radius: 30,
                        shadowOffset: const Offset(2, 2),
                      ),
                      child: Icon(
                        Icons.person_rounded,
                        size: 32,
                        color: isDark
                            ? AppColors.darkBackground
                            : AppColors.charcoal,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                              color: primaryText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            email,
                            style: TextStyle(
                              fontSize: 13,
                              color: secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              Text(
                'ACCOUNT',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                  color: primaryText,
                ),
              ),
              const SizedBox(height: 12),

              _ProfileOptionTile(
                icon: Icons.receipt_long_rounded,
                title: 'My Orders',
                subtitle: 'Track active and past game orders',
                isDark: isDark,
                onTap: () => _showOrdersSheet(context, user?.uid, isDark),
              ),
              _ProfileOptionTile(
                icon: Icons.location_on_rounded,
                title: 'Delivery Address',
                subtitle: 'Manage saved shipping locations',
                isDark: isDark,
                onTap: () => _showAddressSheet(context, user?.uid, isDark),
              ),
              _ProfileOptionTile(
                icon: Icons.credit_card_rounded,
                title: 'Payment Methods',
                subtitle: 'Cash on Delivery & saved cards',
                isDark: isDark,
                onTap: () => _showPaymentSheet(context, user?.uid, isDark),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---- Bottom Sheets ------------------------------------------------------

  void _showOrdersSheet(BuildContext context, String? uid, bool isDark) {
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.charcoal;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.charcoal.withValues(alpha: 0.75);

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        if (uid == null) {
          return _sheetWrapper(
            title: 'My Orders',
            primaryText: primaryText,
            child: Text(
              'Please sign in to view your orders.',
              style: TextStyle(color: secondaryText),
            ),
          );
        }

        return _sheetWrapper(
          title: 'My Orders',
          primaryText: primaryText,
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(uid)
                .collection('orders')
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ),
                );
              }
              final docs = snapshot.data?.docs ?? [];
              if (docs.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'No orders yet. Once you place an order, it will appear here.',
                    style: TextStyle(color: secondaryText, fontSize: 14),
                  ),
                );
              }
              return ListView.separated(
                shrinkWrap: true,
                itemCount: docs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final data = docs[i].data() as Map<String, dynamic>;
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: brutBox(
                      isDark: isDark,
                      color: isDark
                          ? AppColors.darkSurfaceElevated
                          : AppColors.cream,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order #${docs[i].id.substring(0, 6)}',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: primaryText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Total: EGP ${data['total'] ?? 0} • ${data['status'] ?? 'Pending'}',
                          style: TextStyle(color: secondaryText, fontSize: 12),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _showAddressSheet(
    BuildContext context,
    String? uid,
    bool isDark,
  ) async {
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.charcoal;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.charcoal.withValues(alpha: 0.75);

    if (uid == null) return;

    final doc =
        await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final controller = TextEditingController(
      text: (doc.data()?['address'] as String?) ?? '',
    );

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: _sheetWrapper(
          title: 'Delivery Address',
          primaryText: primaryText,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                maxLines: 2,
                style: TextStyle(color: primaryText),
                decoration: InputDecoration(
                  hintText: 'Street, Building, Area, Cairo...',
                  hintStyle: TextStyle(color: secondaryText),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isDark ? AppColors.darkLime : AppColors.lime,
                    foregroundColor: AppColors.charcoal,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () async {
                    await FirebaseFirestore.instance
                        .collection('users')
                        .doc(uid)
                        .set(
                          {'address': controller.text.trim()},
                          SetOptions(merge: true),
                        );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text(
                    'SAVE ADDRESS',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showPaymentSheet(
    BuildContext context,
    String? uid,
    bool isDark,
  ) async {
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.charcoal;

    if (uid == null) return;

    final doc =
        await FirebaseFirestore.instance.collection('users').doc(uid).get();
    String selected =
        (doc.data()?['paymentMethod'] as String?) ?? 'Cash on Delivery';

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => _sheetWrapper(
          title: 'Payment Methods',
          primaryText: primaryText,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: ['Cash on Delivery', 'Credit / Debit Card'].map((method) {
              final isSelected = selected == method;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  isSelected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: isDark ? AppColors.darkPurple : AppColors.purple,
                ),
                title: Text(
                  method,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: primaryText,
                  ),
                ),
                onTap: () async {
                  setState(() => selected = method);
                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(uid)
                      .set(
                        {'paymentMethod': method},
                        SetOptions(merge: true),
                      );
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _sheetWrapper({
    required String title,
    required Color primaryText,
    required Widget child,
  }) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 18,
                color: primaryText,
              ),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class _ProfileOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isDark;
  final VoidCallback onTap;

  const _ProfileOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.charcoal;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.charcoal.withValues(alpha: 0.75);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: brutBox(
          isDark: isDark,
          color: isDark ? AppColors.darkSurface : Colors.white,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkSurfaceElevated
                    : AppColors.cream,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: isDark ? AppColors.darkPurple : AppColors.purple,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                      color: primaryText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: secondaryText),
          ],
        ),
      ),
    );
  }
}