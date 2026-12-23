import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/notification_service.dart';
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
  void initState() {
    super.initState();
    _maybePromptNotifications();
  }

  Future<void> _maybePromptNotifications() async {
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    final granted = await NotificationService.isPermissionGranted();
    if (granted) {
      // الإذن مفعل في النظام: نجدد تسجيل التوكن بصمت
      NotificationService.initialize();
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final prompted = prefs.getBool('notifPromptShown_v12') ?? false;
    if (prompted || !mounted) return;

    await prefs.setBool('notifPromptShown_v12', true);
    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Container(
          decoration: BoxDecoration(
            color: isDark ? LamasatColors.cardDark : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.fromLTRB(
            22,
            16,
            22,
            MediaQuery.of(ctx).viewPadding.bottom + 22,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: LamasatColors.mutedLight.withOpacity(0.35),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LamasatFX.orangeAccent,
                    shape: BoxShape.circle,
                    boxShadow: LamasatFX.orangeGlow(),
                  ),
                  child: const Icon(
                    Icons.notifications_active_rounded,
                    size: 38,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'فعّل الإشعارات ليصلك كل جديد!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              const Text(
                'اسمح بالإشعارات لتصلك عروض لمسات منزلية الحصرية، التخفيضات الفورية، وأحدث المنتجات فور وصولها.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  color: LamasatColors.mutedLight,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: LamasatColors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () async {
                  Navigator.pop(ctx);
                  final ok = await NotificationService.initialize();
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      duration: Duration(seconds: ok ? 3 : 6),
                      backgroundColor:
                          ok ? LamasatColors.success : LamasatColors.orange,
                      content: Text(
                        ok
                            ? 'تم تفعيل الإشعارات بنجاح! ستصلك أحدث عروضنا'
                            : 'النظام أوقف نافذة السماح التلقائية، اضغط لفتح إعدادات الإشعارات مباشرة',
                      ),
                      action: ok
                          ? null
                          : SnackBarAction(
                              label: 'فتح الإعدادات',
                              textColor: Colors.white,
                              onPressed: () {
                                NotificationService
                                    .openAppNotificationSettings();
                              },
                            ),
                    ),
                  );
                },
                icon: const Icon(Icons.check_circle_rounded),
                label: const Text('تفعيل الإشعارات الآن'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('لاحقاً'),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleBackPressed() async {
    if (_index != 0) {
      setState(() => _index = 0);
      return;
    }
    final state = context.read<StoreState>();
    if (state.searchQuery.isNotEmpty) {
      FocusManager.instance.primaryFocus?.unfocus();
      state.clearSearch();
      return;
    }

    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Row(
          children: [
            Icon(Icons.exit_to_app_rounded, color: LamasatColors.orange),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'هل تريد الخروج من المتجر؟',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
        content: const Text(
          'سيتم إغلاق تطبيق لمسات منزلية. يمكنك البقاء لمواصلة التسوق.',
          style: TextStyle(fontSize: 13.5, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('البقاء في المتجر'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: LamasatColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('خروج'),
          ),
        ],
      ),
    );

    if (shouldExit == true) {
      SystemNavigator.pop();
    }
  }

  void _goHome() {
    if (_index != 0) {
      setState(() => _index = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = context.select<StoreState, int>((s) => s.cartCount);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final pages = [
      const HomeScreen(),
      CategoriesScreen(onCategorySelected: _goHome),
      CartScreen(onShopNow: _goHome),
      WishlistScreen(onShopNow: _goHome),
      const AccountScreen(),
    ];

    final navItems = [
      (icon: Icons.home_rounded, label: 'الرئيسية'),
      (icon: Icons.grid_view_rounded, label: 'الأقسام'),
      (icon: Icons.shopping_cart_rounded, label: 'السلة'),
      (icon: Icons.favorite_rounded, label: 'المفضلة'),
      (icon: Icons.person_rounded, label: 'حسابي'),
    ];

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        _handleBackPressed();
      },
      child: Scaffold(
        extendBody: true,
        body: IndexedStack(index: _index, children: pages),
        bottomNavigationBar: SafeArea(
          child: Container(
            margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? LamasatColors.cardDark : LamasatColors.blue,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: LamasatColors.blueDark.withOpacity(0.32),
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
                  color: Colors.white.withOpacity(active ? 1.0 : 0.72),
                );
                if (i == 2 && cartCount > 0) {
                  iconWidget = Badge(
                    backgroundColor: LamasatColors.danger,
                    label: Text('$cartCount'),
                    child: iconWidget,
                  );
                }

                return GestureDetector(
                  onTap: () {
                    FocusManager.instance.primaryFocus?.unfocus();
                    setState(() => _index = i);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: EdgeInsets.symmetric(
                      horizontal: active ? 14 : 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      gradient: active ? LamasatFX.orangeAccent : null,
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
                              color: Colors.white,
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
      ),
    );
  }
}
