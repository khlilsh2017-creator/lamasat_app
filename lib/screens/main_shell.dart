import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/store_state.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'categories_screen.dart';
import 'cart_screen.dart';
import 'wishlist_screen.dart';
import 'account_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final cartCount = context.watch<StoreState>().cartCount;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final pages = [
      const HomeScreen(),
      CategoriesScreen(onCategorySelected: () => setState(() => _index = 0)),
      const CartScreen(),
      const WishlistScreen(),
      const AccountScreen(),
    ];

    final navItems = [
      (icon: Icons.home_rounded, label: 'الرئيسية'),
      (icon: Icons.grid_view_rounded, label: 'الأقسام'),
      (icon: Icons.shopping_cart_rounded, label: 'السلة'),
      (icon: Icons.favorite_rounded, label: 'المفضلة'),
      (icon: Icons.person_rounded, label: 'حسابي'),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: isDark ? LamasatColors.navyDark : LamasatColors.navy,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: LamasatColors.gold.withOpacity(0.45),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.28),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(navItems.length, (i) {
              final active = _index == i;
              final item = navItems[i];
              Widget iconWidget = Icon(
                item.icon,
                size: 22,
                color: active ? LamasatColors.navyDark : Colors.white70,
              );
              if (i == 2 && cartCount > 0) {
                iconWidget = Badge(
                  backgroundColor: LamasatColors.danger,
                  label: Text('$cartCount'),
                  child: iconWidget,
                );
              }

              return GestureDetector(
                onTap: () => setState(() => _index = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: EdgeInsets.symmetric(
                    horizontal: active ? 14 : 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: active ? LamasatFX.goldAccent : null,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      iconWidget,
                      if (active) ...[
                        const SizedBox(width: 6),
                        Text(
                          item.label,
                          style: const TextStyle(
                            color: LamasatColors.navyDark,
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
